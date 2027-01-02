"""Builds the Play bundle (aab) or the emulator APK (test), signed with the upload key in ~/.secrets.

    python -X utf8 tools/play/build.py aab|test|phone

phone is the same app as test for 64-bit ARM phones only, which makes it much smaller to copy over.

Everything heavy lives under F:\\HordefallAssets\\release (C: is nearly full). mobile/android is a junction
to it, made on the first run from the installed export templates.
"""
import os, subprocess, sys, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MOBILE = ROOT / 'mobile'
HEAVY = Path('F:/HordefallAssets/release')
GODOT = Path.home() / '.cache/runavelle-tools/godot/Godot_v4.7.2-stable_win64_console.exe'
SOURCE = Path(os.environ['APPDATA']) / 'Godot/export_templates/4.7.2.stable/android_source.zip'


def template():
    android, real = MOBILE / 'android', HEAVY / 'android'
    (real / 'build').mkdir(parents=True, exist_ok=True)
    if not android.exists():
        subprocess.run(['cmd', '/c', 'mklink', '/J', str(android), str(real)], check=True, capture_output=True)
    if not (real / 'build' / 'build.gradle').exists():
        with zipfile.ZipFile(SOURCE) as z:
            z.extractall(real / 'build')
        (real / 'build' / '.gdignore').write_text('')
        (real / '.build_version').write_text('4.7.2.stable')


def main():
    kind = sys.argv[1] if len(sys.argv) > 1 else ''
    preset, out = {'aab': ('Play', 'Hordefall.aab'), 'test': ('Android test', 'Hordefall-test.apk'),
                   'phone': ('Android test', 'Hordefall-phone.apk')}.get(kind, (None, None))
    if not preset:
        sys.exit(__doc__)
    template()
    for d in ('out', 'gradle', 'tmp'):
        (HEAVY / d).mkdir(parents=True, exist_ok=True)
    key = dict(line.split('=', 1) for line in (Path.home() / '.secrets/hordefall-upload.properties').read_text().splitlines() if '=' in line)
    env = dict(os.environ, GRADLE_USER_HOME=str(HEAVY / 'gradle'), GRADLE_OPTS='-Dorg.gradle.daemon=false', TEMP=str(HEAVY / 'tmp'), TMP=str(HEAVY / 'tmp'),
               GODOT_ANDROID_KEYSTORE_RELEASE_PATH=key['storeFile'], GODOT_ANDROID_KEYSTORE_RELEASE_USER=key['keyAlias'],
               GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=key['storePassword'])
    project = (MOBILE / 'project.godot').read_bytes()
    presets = (MOBILE / 'export_presets.cfg').read_bytes()
    if kind == 'phone':
        at = presets.index(b'name="Android test"')
        (MOBILE / 'export_presets.cfg').write_bytes(presets[:at] + presets[at:].replace(b'armeabi-v7a=true', b'armeabi-v7a=false', 1).replace(b'x86_64=true', b'x86_64=false', 1))
    target = HEAVY / 'out' / out
    target.unlink(missing_ok=True)
    log = HEAVY / 'out' / f'build-{kind}.log'
    with open(log, 'w', encoding='utf-8') as f:
        code = subprocess.run([str(GODOT), '--headless', '--path', str(MOBILE), '--export-release', preset, str(target)],
                              env=env, stdout=f, stderr=subprocess.STDOUT, timeout=1500).returncode
    # the editor may rewrite the project file while exporting
    if (MOBILE / 'project.godot').read_bytes() != project:
        (MOBILE / 'project.godot').write_bytes(project)
    if (MOBILE / 'export_presets.cfg').read_bytes() != presets:
        (MOBILE / 'export_presets.cfg').write_bytes(presets)
    if code or not target.is_file():
        bad = [l for l in log.read_text(encoding='utf-8', errors='replace').splitlines() if 'ERROR' in l or 'error:' in l or 'FAILED' in l]
        sys.exit('\n'.join(bad[:20] + [f'BUILD FAILED, log: {log}']))
    print(f'OK {target} {target.stat().st_size / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
