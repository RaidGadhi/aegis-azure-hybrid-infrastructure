#!/usr/bin/env python3
"""Report sampled availability and intervals; never infer exact downtime."""
import csv
import json
import sys
from pathlib import Path


def summarize(path):
    with Path(path).open(newline='', encoding='utf-8') as stream:
        rows = list(csv.DictReader(stream))
    if not rows:
        raise ValueError('no samples')
    times = [float(r['elapsed_s']) for r in rows]
    if any(b <= a for a, b in zip(times, times[1:])):
        raise ValueError('timestamps must increase')
    if any(r['ok'] not in ('0', '1') for r in rows):
        raise ValueError('invalid sample status')
    outages = []
    i = 0
    while i < len(rows):
        if rows[i]['ok'] == '1':
            i += 1
            continue
        first = i
        while i < len(rows) and rows[i]['ok'] == '0':
            i += 1
        outages.append({
            'first_failed_sample_s': times[first],
            'last_failed_sample_s': times[i-1],
            'first_recovered_sample_s': times[i] if i < len(rows) else None,
            'prior_healthy_sample_s': times[first-1] if first else None,
            'sampled_failure_to_recovery_s': round(times[i]-times[first], 3) if i < len(rows) else None,
        })
    good = sum(r['ok'] == '1' for r in rows)
    return {'samples': len(rows), 'successful': good, 'failed': len(rows)-good,
            'sample_success_percent': round(100*good/len(rows), 3),
            'observed_nodes': sorted({r['node'] for r in rows if r['ok']=='1'}),
            'outage_intervals': outages,
            'note': 'Sample-based observation, not an exact outage duration or SLA; null means censored.'}


if __name__ == '__main__':
    print(json.dumps(summarize(sys.argv[1]), indent=2))
