#!/usr/bin/env python3
import json
import sys
import time

initialized = False
for line in sys.stdin:
    request = json.loads(line)
    method = request['method']
    if method == 'initialized':
        initialized = True
        continue
    if method == 'initialize':
        result = {'userAgent': 'fixture'}
    elif method == 'account/rateLimits/read':
        assert initialized, 'read occurred before handshake completed'
        result = {'rateLimits': {
            'primary': {'usedPercent': 24, 'windowDurationMins': 300, 'resetsAt': 2000000000},
            'secondary': {'usedPercent': 61, 'windowDurationMins': 10080, 'resetsAt': 2000400000}
        }}
        # Ignore unrelated notifications and mismatched responses, even in one chunk.
        sys.stdout.write('{"method":"test/notification","params":{}}\n{"id":9999,"result":{}}\n')
        sys.stdout.flush()
    else:
        raise AssertionError(method)
    payload = json.dumps({'id': request['id'], 'result': result}) + '\n'
    # Exercise split frames (including UTF-8 boundaries in real responses).
    sys.stdout.write(payload[:12])
    sys.stdout.flush()
    time.sleep(0.01)
    sys.stdout.write(payload[12:])
    sys.stdout.flush()
