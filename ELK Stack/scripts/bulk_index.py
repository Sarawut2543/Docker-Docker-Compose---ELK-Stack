#!/usr/bin/env python3
import re, json, requests, sys
pattern=re.compile(r'(?P<ts>\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}) (?P<level>\w+) (?P<msg>.*)')
bulk=[]
try:
    with open('logs/app.log','r',encoding='utf-8') as f:
        for line in f:
            line=line.strip()
            if not line:
                continue
            m=pattern.match(line)
            if not m:
                ts='2025-11-12T00:00:00Z'
                idx='elk-2025.11.12'
                action={"index":{"_index": idx}}
                src={"@timestamp":ts, "message":line}
            else:
                ts=m.group('ts').replace(' ','T') + 'Z'
                level=m.group('level')
                msg=m.group('msg')
                idx='elk-' + m.group('ts')[:10].replace('-','.')
                action={"index":{"_index": idx}}
                src={"@timestamp":ts, "message":msg, "level":level, "log_timestamp":m.group('ts'), "event":{"original":line}}
            bulk.append(json.dumps(action))
            bulk.append(json.dumps(src))
    body='\n'.join(bulk)+'\n'
    url='http://host.docker.internal:9200/_bulk'
    headers={'Content-Type':'application/x-ndjson'}
    print('Bulk lines:', len(bulk))
    r=requests.post(url, data=body.encode('utf-8'), headers=headers)
    print('Status', r.status_code)
    print(r.text[:2000])
except Exception as e:
    print('ERROR', e)
    sys.exit(1)
