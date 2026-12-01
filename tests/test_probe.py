import csv
import importlib.util
import pathlib
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = pathlib.Path(__file__).resolve().parents[1]


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'resilience-tests' / f'{name}.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


probe = load('probe')
summary = load('summarize')


class Handler(BaseHTTPRequestHandler):
    healthy = True
    def do_GET(self):
        self.send_response(200 if self.healthy else 503)
        self.end_headers()
        self.wfile.write(b'{"status":"ok","node":"test-node"}')
    def log_message(self, *_):
        pass


class ProbeTest(unittest.TestCase):
    def test_real_http_failure_recovery(self):
        server = ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        url = f'http://127.0.0.1:{server.server_port}/health'
        try:
            self.assertTrue(probe.sample(url, 0.8)[0])
            Handler.healthy = False
            self.assertFalse(probe.sample(url, 0.8)[0])
            Handler.healthy = True
            self.assertTrue(probe.sample(url, 0.8)[0])
            with tempfile.TemporaryDirectory() as tmp:
                out = pathlib.Path(tmp) / 'probe.csv'
                probe.run(url, out, 0.25, 0.1, 0.09)
                result = summary.summarize(out)
                self.assertGreaterEqual(result['samples'], 2)
                self.assertEqual(result['failed'], 0)
                self.assertEqual(result['observed_nodes'], ['test-node'])
                with self.assertRaises(FileExistsError):
                    probe.run(url, out, 0.1, 0.1, 0.09)
        finally:
            server.shutdown()
            server.server_close()
            thread.join()

    def test_outage_and_censoring(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = pathlib.Path(tmp) / 'sample.csv'
            with out.open('w', newline='') as f:
                w = csv.DictWriter(f, fieldnames=probe.FIELDS)
                w.writeheader()
                for t, ok in enumerate([1, 0, 0, 1, 0]):
                    w.writerow({'elapsed_s': t, 'ok': ok, 'node': 'test-node' if ok else ''})
            result = summary.summarize(out)
            self.assertEqual(result['sample_success_percent'], 40)
            self.assertEqual(result['outage_intervals'][0]['sampled_failure_to_recovery_s'], 2)
            self.assertIsNone(result['outage_intervals'][1]['first_recovered_sample_s'])

    def test_invalid_interval(self):
        with self.assertRaises(ValueError):
            probe.run('http://localhost', 'unused.csv', 1, 0.1, 0.5)

if __name__ == '__main__':
    unittest.main()
