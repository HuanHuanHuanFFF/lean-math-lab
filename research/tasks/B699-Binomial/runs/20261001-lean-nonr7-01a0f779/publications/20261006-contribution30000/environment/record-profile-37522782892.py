"""Aggregate ordinary CI evidence; this script does not execute Lean or Docker."""
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import json
import re

here = Path(__file__).resolve().parent
evidence = Path('D:/ResearchArtifacts/b699-contribution-validation-20261006/37522782892')

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

binding = json.loads((evidence / 'PROFILING-INPUT-BINDING.json').read_text())
results = json.loads((evidence / 'PROFILING-RESULTS.json').read_text())
assert binding['sourceCommit'] == 'ad824755e653fea7f13f4e56037854aa656d0e5b'
assert binding['probeManifestSha256'] == '5accd3181fada21c903a5d2e1e25fd52db04d4f37329595b09c0217917db3161'
helper_matches = {name: digest(here / name) == expected for name, expected in binding['helpers'].items()}
assert all(helper_matches.values())
rows = []
for item in results:
    label = 'probe-' + item['id']
    life_path = evidence / (label + '-CONTAINER-LIFECYCLE.json')
    lifecycle = json.loads(life_path.read_text())
    obj_path = evidence / (label + '-OBJECT-BINDING.json')
    object_binding = json.loads(obj_path.read_text())
    log_path = evidence / (label + '.log')
    assert digest(log_path) == item['logSha256']
    metrics = {}
    for sample in lifecycle['samples']:
        for line in sample['metrics'].splitlines():
            if line.startswith('B699_METRIC '):
                words = line.split()
                key = words[1] + (':' + words[2] if len(words) == 4 else '')
                metrics[key] = max(metrics.get(key, 0), int(words[-1]))
    state = lifecycle['finalContainerState']
    protection = state['HostConfig']
    source = next(p for p in binding['probes'] if p['id'] == item['id'])
    assert source['sha256'] == item['sourceSha256'] == lifecycle['sourceSha256']
    assert item['exitCode'] == 0 and item['objectExists'] and not item['completeJsonErrors']
    assert state['State']['ExitCode'] == 0 and not state['State']['OOMKilled'] and not state['State']['Running']
    assert lifecycle['cleanupConfirmed'] and re.fullmatch('[a-f0-9]{64}', lifecycle['cleanupTarget'])
    assert state['Id'] == lifecycle['cleanupTarget'] and not lifecycle['supervisorKilledStillRunningOwnedContainer']
    assert protection['Memory'] == protection['MemorySwap'] == lifecycle['memoryMiB'] * 1024 ** 2
    assert protection['ReadonlyRootfs'] and protection['NetworkMode'] == 'none'
    assert protection['PidsLimit'] == 1024 and protection['CapDrop'] == ['ALL']
    assert 'no-new-privileges' in protection['SecurityOpt']
    log_lines = log_path.read_text(errors='replace').splitlines()
    timers = [line for line in log_lines if line.startswith('B699_DIAGNOSTIC_TIMER ')]
    leases = [line for line in log_lines if line.startswith('B699_HARD_DEADLINE ')]
    assert len(timers) == 1 and 'timeout (GNU coreutils)' in timers[0]
    adapter = evidence / Path(lifecycle['command'][1]).name
    assert digest(adapter) == lifecycle['adapterSha256']
    before = json.loads((evidence / ('resource-before-' + label + '.json')).read_text())
    rows.append({
        'id': item['id'], 'root': source['root'], 'sourceSha256': source['sha256'],
        'exitCode': item['exitCode'], 'elapsedSeconds': item['elapsedSeconds'],
        'logSha256': digest(log_path), 'lifecycleSha256': digest(life_path),
        'objectBinding': object_binding, 'objectBindingFileSha256': digest(obj_path),
        'adapterSha256': digest(adapter), 'actualCommand': lifecycle['command'],
        'sampleCount': len(lifecycle['samples']), 'sampledMetricsMax': metrics,
        'memoryPeakIsFinal': lifecycle['memoryPeakIsFinal'],
        'finalState': state['State'], 'actualProtection': protection,
        'cleanupConfirmed': lifecycle['cleanupConfirmed'],
        'GNUtimeoutMarkers': timers, 'absoluteDeadlineMarkers': leases,
        'hardDeadlineUtc': lifecycle['hardDeadlineUtc'],
        'actualInnerTimeoutSeconds': lifecycle['innerTimeoutSeconds'],
        'heartbeatLimit': lifecycle['heartbeatLimit'],
        'hostAvailableBudgetBeforeBytes': before['availableBudgetBytes'],
        'hostFreeDiskBeforeBytes': before['freeDiskBytes'],
        'proofAccepted': False,
    })
report = {
    'runId': 37522782892, 'recordedAt': datetime.now(timezone.utc).isoformat(),
    'owner': '/root/b699_contribution_environment', 'intakeDirectory': str(evidence),
    'sourceCommit': binding['sourceCommit'], 'probeManifestSha256': binding['probeManifestSha256'],
    'helperFreezeMatches': helper_matches, 'rows': rows,
    'conclusion': 'four independent diagnostics compiled; new factorial carrier works for the same 15-edge tail; full Middle and original S remain pending',
    'causalLimit': 'isolated basis product and old plain checker also passed; neither WF gcd nor product is proven to cause the earlier combined-carrier OOM',
    'peakLimit': 'sampled live memory.peak, not a guaranteed final peak',
    'nativeLeanExecutedByIntake': False, 'proofAccepted': False,
}
(here / 'ACTUAL-PROFILING-37522782892.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8', newline='\n')
print(json.dumps({'runId': report['runId'], 'allProtectionsAndBindingsMatched': True,
    'rows': [{'id': r['id'], 'exitCode': r['exitCode'], 'elapsedSeconds': r['elapsedSeconds'],
              'sampledPeakBytes': r['sampledMetricsMax'].get('memory.peak'),
              'OOMKilled': r['finalState']['OOMKilled'], 'cleanupConfirmed': r['cleanupConfirmed']} for r in rows],
    'proofAccepted': False}))
