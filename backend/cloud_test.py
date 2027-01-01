"""Runs mobile/qa/rel_cloud_test.gd against the real project.

Turns e-mail sign-in on for the length of the test, makes a throwaway account with the admin API, runs the
test, then removes the account and turns e-mail sign-in off again. The management token is read from
~/.secrets; the service-role key stays in memory and is never printed.

    python -X utf8 backend/cloud_test.py <godot console executable>
"""
import json, os, secrets, subprocess, sys, time, urllib.error, urllib.request
from pathlib import Path

REF = 'eebyhdrgdijvtumbpjui'
ROOT = Path(__file__).resolve().parent.parent
TOKEN = (Path.home() / '.secrets' / 'supabase-piratefury-token.txt').read_text().strip()


def call(url, key, method='GET', body=None):
    head = {'Authorization': 'Bearer ' + key, 'apikey': key, 'User-Agent': 'winka-release/1.0', 'Content-Type': 'application/json'}
    req = urllib.request.Request(url, data=None if body is None else json.dumps(body).encode(), method=method, headers=head)
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            text = r.read().decode()
            return r.status, json.loads(text) if text else None
    except urllib.error.HTTPError as e:
        return e.code, None


def admin(method, path, body=None):
    return call('https://api.supabase.com/v1/projects/' + REF + path, TOKEN, method, body)


def main():
    keys = admin('GET', '/api-keys?reveal=true')[1]
    service = next(k['api_key'] for k in keys if k.get('name') == 'service_role')
    base = f'https://{REF}.supabase.co/auth/v1/admin/users'
    email, password = f'cloudtest-{secrets.token_hex(4)}@example.com', secrets.token_urlsafe(24)
    admin('PATCH', '/config/auth', {'external_email_enabled': True})
    try:
        time.sleep(8)
        status, user = call(base, service, 'POST', {'email': email, 'password': password, 'email_confirm': True})
        if status >= 300:
            sys.exit(f'could not create the test account: {status}')
        env = dict(os.environ, CLOUD_EMAIL=email, CLOUD_PASSWORD=password)
        out = subprocess.run([sys.argv[1], '--headless', '--path', str(ROOT / 'mobile'), '-s', 'res://qa/rel_cloud_test.gd', '--', '--save=rel_cloud'],
                             env=env, capture_output=True, text=True, encoding='utf-8', timeout=300)
        for line in (out.stdout + out.stderr).splitlines():
            if line.startswith(('CLOUD', 'FAIL')) or 'ERROR' in line:
                print(line)
    finally:
        # Whatever happened, the throwaway account goes (a passing test has already deleted it).
        for u in (call(base, service)[1] or {}).get('users', []):
            if u.get('email') == email:
                call(base + '/' + u['id'], service, 'DELETE')
        admin('PATCH', '/config/auth', {'external_email_enabled': False})
    left = len((call(base, service)[1] or {}).get('users', []))
    print('users left:', left, '| email sign-in on:', admin('GET', '/config/auth')[1]['external_email_enabled'])
    sys.exit(out.returncode)


if __name__ == '__main__':
    main()
