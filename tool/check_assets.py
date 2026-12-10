"""Static asset/schema checks only; not a substitute for Flutter analyze/test."""
import json
from pathlib import Path
import re
import sqlite3
import wave
import xml.etree.ElementTree as ET

root=Path(__file__).resolve().parents[1]
catalog=json.loads((root/'assets/catalog.json').read_text(encoding='utf-8'))
assert len({c['id'] for c in catalog})==len(catalog)
for kind in ['video','audio']:
    assert sum(c['kind']==kind for c in catalog)>=12
for c in catalog:
    if c['kind']=='audio':
        with wave.open(str(root/c['uri'])) as w:
            assert w.getnframes()>0 and w.getframerate()==22050
    if c['kind']=='video':
        assert re.fullmatch(r'[A-Za-z0-9_-]{11}',c['uri'])
for mood in ['Thư giãn','Tập trung','Năng động']:
    for kind in ['video','audio']:
        assert sum(c['kind']==kind and mood in c['tags'] for c in catalog)>=3
ET.parse(root/'android/app/src/main/AndroidManifest.xml')
for xml in (root/'android/app/src/main/res').rglob('*.xml'):ET.parse(xml)
sql=(root/'lib/data/database.dart').read_text(encoding='utf-8')
db=sqlite3.connect(':memory:')
db.execute('PRAGMA foreign_keys = ON')
for table in re.findall(r"db.execute\(\s*'(CREATE TABLE [^']+)'\s*,?\s*\)",sql):db.execute(table)
assert db.execute("SELECT count(*) FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'").fetchone()[0]==6
db.execute("INSERT INTO content(id,kind,body) VALUES('a','audio','{}')")
db.execute("INSERT INTO playlist(name) VALUES('Test')")
db.execute("INSERT INTO playlist_item VALUES(1,'a',0)")
try:
    db.execute("INSERT INTO playlist_item VALUES(1,'a',1)")
    raise AssertionError('Duplicate accepted')
except sqlite3.IntegrityError:pass
try:
    db.execute("INSERT INTO playlist(name) VALUES('   ')")
    raise AssertionError('Invalid name accepted')
except sqlite3.IntegrityError:pass
db.execute('DELETE FROM playlist WHERE id=1')
assert db.execute('SELECT count(*) FROM playlist_item').fetchone()[0]==0
assert db.execute('SELECT count(*) FROM content').fetchone()[0]==1
print('PASS: 12 audio files, 12 video IDs, mood coverage, Android XML, SQLite schema constraints and cascade.')
