#!/usr/bin/env python3
"""Sample an HTTP endpoint from outside the failure domain; no cloud dependencies."""
import argparse
import csv
import datetime as dt
import json
import time
import urllib.request
from pathlib import Path

FIELDS = ['utc', 'elapsed_s', 'ok', 'latency_ms', 'node', 'error']


def sample(url, timeout):
    start = time.monotonic()
    try:
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        with opener.open(url, timeout=timeout) as response:
            body = json.loads(response.read(8192))
            if response.status != 200 or body.get('status') != 'ok' or not body.get('node'):
                raise ValueError('invalid health response')
            return True, round((time.monotonic() - start) * 1000, 2), body['node'], ''
    except (OSError, ValueError, TypeError, AttributeError) as exc:
        return False, round((time.monotonic() - start) * 1000, 2), '', str(exc)


def run(url, output, duration, interval=1, timeout=0.8):
    if not 0 < timeout <= interval or duration <= 0:
        raise ValueError('require 0 < timeout <= interval and positive duration')
    output = Path(output)
    output.parent.mkdir(parents=True, exist_ok=True)
    start = time.monotonic()
    with output.open('x', newline='', encoding='utf-8') as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS)
        writer.writeheader()
        while (elapsed := time.monotonic() - start) < duration:
            stamp = dt.datetime.now(dt.timezone.utc).isoformat()
            ok, latency, node, error = sample(url, timeout)
            writer.writerow(dict(utc=stamp, elapsed_s=round(elapsed, 3), ok=int(ok),
                                 latency_ms=latency, node=node, error=error))
            stream.flush()
            time.sleep(max(0, interval - (time.monotonic() - start - elapsed)))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('url')
    parser.add_argument('output')
    parser.add_argument('--duration', type=float, default=120)
    parser.add_argument('--interval', type=float, default=1)
    parser.add_argument('--timeout', type=float, default=0.8)
    args = parser.parse_args()
    run(args.url, args.output, args.duration, args.interval, args.timeout)
