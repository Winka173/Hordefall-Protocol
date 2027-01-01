"""Sends store/play/data_safety.csv to Play. Run only after the owner approves: python -X utf8 tools/play/data_safety.py --send"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import play

if '--send' not in sys.argv:
    sys.exit(__doc__)
text = (Path(__file__).resolve().parents[2] / 'store/play/data_safety.csv').read_text(encoding='utf-8')
play.service().applications().dataSafety(packageName=play.DEFAULT_PACKAGE, body={'safetyLabels': text}).execute()
print('data safety sent')
