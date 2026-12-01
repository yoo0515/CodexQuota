#!/usr/bin/env python3
import json
import sys
for line in sys.stdin:
    request = json.loads(line)
    if 'id' not in request:
        continue
    if request['method'] == 'initialize':
        response = {'id': request['id'], 'result': {}}
    else:
        response = {'id': request['id'], 'error': {'code': -32001, 'message': 'SECRET_SENTINEL account@example.invalid'}}
    print(json.dumps(response), flush=True)
