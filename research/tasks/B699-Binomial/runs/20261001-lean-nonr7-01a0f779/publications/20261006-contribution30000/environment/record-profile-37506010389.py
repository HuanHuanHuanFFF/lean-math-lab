"""Bounded field aggregation of actual ordinary Linux diagnostics, no execution."""
from pathlib import Path
from datetime import datetime,timezone
import hashlib
import json
import re

here=Path(__file__).resolve().parent
evidence=Path('D:/ResearchArtifacts/b699-contribution-validation-20261006/37506010389')
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
binding=json.loads((evidence/'PROFILING-INPUT-BINDING.json').read_text())
results=json.loads((evidence/'PROFILING-RESULTS.json').read_text())
diagnosis=json.loads((evidence/'DIAGNOSIS.json').read_text())
expected=json.loads((here/'PROFILING-RUNNER-FREEZE.json').read_text())['files']
helper_match={name:(digest==expected[name]) for name,digest in binding['helpers'].items()}
assert all(helper_match.values()),'actual helper freeze mismatch'
assert binding['probeManifestSha256']=='0cf374bcd59a2bb392514e6efa8169c3043310a0de3ded4c2221863bbe67e96d'
rows=[]
for item in results:
    identifier=item['id']
    label='probe-'+identifier
    path=evidence/(label+'-CONTAINER-LIFECYCLE.json')
    lifecycle=json.loads(path.read_text())
    log=evidence/(label+'.log')
    log_text=log.read_text(errors='replace')
    metrics={}
    for sample in lifecycle['samples']:
        for line in sample['metrics'].splitlines():
            if line.startswith('B699_METRIC '):
                words=line.split()
                key=words[1]+(':'+words[2] if len(words)==4 else '')
                number=int(words[-1])
                metrics[key]=max(metrics.get(key,0),number)
    state=lifecycle['finalContainerState']
    config=state['HostConfig']
    guards=[line for line in log_text.splitlines() if line.startswith('B699_RESOURCE_CONTRACT path=')]
    timers=[line for line in log_text.splitlines() if line.startswith('B699_DIAGNOSTIC_TIMER ')]
    script=evidence/Path(lifecycle['command'][1]).name
    script_text=script.read_text()
    errors=[{'pos':message.get('pos'),'kind':message.get('kind'),'data':message.get('data','')[:1200]}
            for message in item['completeJsonErrors']]
    before=json.loads((evidence/('resource-before-'+label+'.json')).read_text())
    binary=json.loads((evidence/'BINARIES.json').read_text())
    row={'id':identifier,'exitCode':item['exitCode'],'elapsedSeconds':item['elapsedSeconds'],
        'sourceSha256':item['sourceSha256'],'logSha256':sha(log),'lifecycleSha256':sha(path),
        'lifecycleBytes':path.stat().st_size,'sampleCount':len(lifecycle['samples']),
        'sampledPeakBytes':metrics.get('memory.peak'),'sampledCurrentMaxBytes':metrics.get('memory.current'),
        'sampledCpuUsageUsecMax':metrics.get('cpu.stat:usage_usec'),
        'sampledMemoryOomCountMax':metrics.get('memory.events:oom'),
        'sampledMemoryOomKillCountMax':metrics.get('memory.events:oom_kill'),
        'memoryPeakIsFinal':lifecycle['memoryPeakIsFinal'],'sampledPidsCurrentMax':metrics.get('pids.current'),
        'GNUtimeoutMarkers':timers,'guardRecords':guards,'actualDockerProtection':config,
        'finalState':state['State'],'cleanupConfirmed':lifecycle['cleanupConfirmed'],
        'cleanupTargetIs64Hex':bool(re.fullmatch('[0-9a-f]{64}',lifecycle['cleanupTarget'])),
        'ownedContainerIdSameAsCleanupTarget':state['Id']==lifecycle['cleanupTarget'],
        'supervisorKilledStillRunning':item['supervisorKilledStillRunningOwnedContainer'],
        'actualInnerTimeoutSeconds':lifecycle['innerTimeoutSeconds'],'actualKillAfterSeconds':lifecycle['innerKillAfterSeconds'],
        'hostSupervisorDeadlineSeconds':lifecycle['hostSupervisorDeadlineSeconds'],
        'hostAvailableBudgetBeforeBytes':before['availableBudgetBytes'],'hostFreeDiskBeforeBytes':before['freeDiskBytes'],
        'hostCpuAffinityCount':before['cpuAffinityCount'],'objectExists':item['objectExists'],
        'completeJsonErrors':errors,'LeanVersion':binary['version'],
        'adapterSha256':sha(script),'adapterBindingMatches':sha(script)==lifecycle['adapterSha256'],
        'readOnlyGuardMount':',dst=/contrib-resource/guard.sh,readonly' in script_text,
        'readOnlyEntryAndMetrics':all(',dst=/contrib-resource/'+part+'.sh,readonly' in script_text for part in ('entry','metrics')),
        'innerEntryInvokedAfterGuard':'guard.sh "$memory_mb" /bin/sh /contrib-resource/entry.sh "$timeout_seconds" "$lean_binary"' in script_text,
        'capDropAll':'--cap-drop ALL' in script_text,'noNewPrivileges':'--security-opt no-new-privileges' in script_text,
        'coreDumpDisabled':'--ulimit core=0' in script_text,'proofAccepted':False}
    assert len(timers)==1 and timers[0].startswith('B699_DIAGNOSTIC_TIMER timeout (GNU coreutils)'), 'actual trusted timer missing'
    assert row['cleanupConfirmed'] and row['cleanupTargetIs64Hex'] and row['ownedContainerIdSameAsCleanupTarget']
    assert not state['State']['Running'] and not state['State']['OOMKilled']
    assert config['Memory']==lifecycle['memoryMiB']*1024**2==config['MemorySwap']
    assert config['PidsLimit']==1024 and config['ReadonlyRootfs'] and config['NetworkMode']=='none'
    assert config['CapDrop']==['ALL'] and 'no-new-privileges' in config['SecurityOpt']
    assert all(row[field] for field in ('adapterBindingMatches','readOnlyGuardMount','readOnlyEntryAndMetrics',
        'innerEntryInvokedAfterGuard','capDropAll','noNewPrivileges','coreDumpDisabled'))
    rows.append(row)
report={'runId':37506010389,'recordedAt':datetime.now(timezone.utc).isoformat(),
    'sourceCommit':binding['sourceCommit'],'owner':'/root/b699_contribution_environment',
    'intakeDirectory':str(evidence),'diagnosis':diagnosis,'helperFreezeMatches':helper_match,
    'probeManifestSha256':binding['probeManifestSha256'],'rows':rows,
    'conclusion':'actual trusted timing/protections/own cleanup confirmed;3 A151 prefix/subset compile0;2 Above prefixes compile1;no S acceptance',
    'sampledPeakLimitation':'memory.peak read while live, not necessarily final; missing exit-instant peak not inferred',
    'nativeLeanExecutedByIntake':False,'proofAccepted':False}
(here/'ACTUAL-PROFILING-37506010389.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8',newline='\n')
print(json.dumps({'runId':report['runId'],'sourceCommit':report['sourceCommit'],'helperMatches':all(helper_match.values()),'diagnosis':diagnosis}))
for row in rows:
    print(json.dumps({key:row[key] for key in ('id','exitCode','elapsedSeconds','sampleCount','sampledPeakBytes',
        'sampledCpuUsageUsecMax','sampledMemoryOomKillCountMax','GNUtimeoutMarkers','cleanupConfirmed','supervisorKilledStillRunning','completeJsonErrors')}))
