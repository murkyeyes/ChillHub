"""Import public metadata for music videos; never download their media."""
import json
from pathlib import Path
import urllib.parse
import urllib.request

root = Path(__file__).resolve().parents[1]
path = root / 'assets/catalog.json'
catalog = json.loads(path.read_text(encoding='utf-8'))
report_path = root / 'assets/music-sources.json'
previous = {item['id']: item for item in json.loads(report_path.read_text(encoding='utf-8'))} if report_path.exists() else {}
selections = {
    'Nhạc Việt': ['knW7-x7Y7RE', 'psZ1g9fMfeo', '6t-MjBazs3o', 'abPmZCZZrFA', 'ddaEtFOsFeM', 'UVbv-PJXm14'],
    'US/UK': ['83RUhxsfLWs', 'kXptPzKNMq4', 'CYDP_8UTAus', 'e-ORhEE9VVg', 'nfWlot6h_JM', 'JGwWNGJdvx8', '2Vv-BfVoq4g', '4NRXx6U8ABQ', 'LjhCEhWiKXk', 'YQHsXMglC9A', 'yKNxeF4KMsY', 'zlJDTxahav0'],
}
report = []
for region, ids in selections.items():
    for index, video in enumerate(ids):
        endpoint = 'https://www.youtube.com/oembed?' + urllib.parse.urlencode({'url': f'https://www.youtube.com/watch?v={video}', 'format': 'json'})
        try:
            with urllib.request.urlopen(endpoint, timeout=15) as response:
                meta = json.load(response)
            content = dict(id=f'youtube-{video}', kind='video', title=meta['title'], source='YouTube', creator=meta['author_name'], uri=video, image=meta.get('thumbnail_url', ''), summary='', tags=['music', region, 'Âm nhạc', ['Thư giãn', 'Năng động', 'Tập trung'][index % 3]], category='', published=None)
            old = next((item for item in catalog if item['id'] == content['id']), None)
            if old and 'embed-tested' in old.get('tags', []):
                content['tags'].append('embed-tested')
            catalog = [c for c in catalog if c['id'] != content['id']] + [content]
            report.append(dict(id=video, region=region, title=meta['title'], channel=meta['author_name'], channel_url=meta.get('author_url'), status='metadata verified', playback=previous.get(video, {}).get('playback', 'not yet verified')))
        except Exception as error:
            report.append(dict(id=video, region=region, status=type(error).__name__))
path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2), encoding='utf-8')
(root / 'assets/music-sources.json').write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
print(json.dumps(report, ensure_ascii=True, indent=2))
