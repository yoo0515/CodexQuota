#!/usr/bin/env python3
"""Offline release hygiene check. Reports file/category only, never matched secrets.
This is a heuristic scan, not a substitute for review or credential revocation.
"""
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parent.parent
excluded = {'.git', '.build', 'release', 'dist', '.local', 'backups', '__pycache__'}
patterns = {
    'personal absolute home path': re.compile(rb'/(?:Users|home)/[A-Za-z0-9_.-]+/'),
    'OpenAI-like secret': re.compile(rb'\bsk-(?:proj-|svcacct-)?[A-Za-z0-9_-]{24,}'),
    'GitHub-like token': re.compile(rb'\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{30,})'),
    'AWS access key': re.compile(rb'\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'),
    'private key material': re.compile(rb'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
    'JWT-like value': re.compile(rb'\beyJ[A-Za-z0-9_-]{16,}\.[A-Za-z0-9_-]{16,}\.[A-Za-z0-9_-]{16,}'),
    'credential assignment': re.compile(rb'''(?i)(?:api[_-]?key|access[_-]?token|refresh[_-]?token|cookie|authorization)\s*[:=]\s*["'][^"'\r\n]{16,}["']'''),
}
# Also catch this machine's actual home bytes in compiled binaries.
private_home = str(Path.home()).encode()
forbidden_names = {'auth.json', 'credentials.json', '.env', 'id_rsa', 'id_ed25519'}
files = [p for p in root.rglob('*') if p.is_file() and not any(part in excluded for part in p.relative_to(root).parts)]
app = root / 'dist/CodexQuota.app'
if app.exists():
    files.extend(p for p in app.rglob('*') if p.is_file())
failures = []
for path in files:
    data = path.read_bytes()
    relative = str(path.relative_to(root))
    if path.name in forbidden_names or path.suffix in {'.p12', '.p8', '.pem', '.key', '.mobileprovision'}:
        failures.append((relative, 'credential-like file name'))
    for category, expression in patterns.items():
        if expression.search(data):
            failures.append((relative, category))
    if len(private_home) > 6 and private_home in data:
        failures.append((relative, 'current machine home directory'))
for relative, category in sorted(set(failures)):
    print(f'FAIL: {relative}: {category}')
if failures:
    sys.exit(1)
print(f'PASS: {len(files)} source/resource/app files scanned; no selected secret or private-path patterns found.')
if (root / '.git').exists():
    remotes = subprocess.check_output(['git', 'remote'], cwd=root, text=True).strip()
    print('Git remote configured: ' + ('yes (review URL separately)' if remotes else 'no'))
