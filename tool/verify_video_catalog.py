"""Fetch public metadata only; never download video/audio or claim playback passed."""
from pathlib import Path
import json
import urllib.parse
import urllib.request

root=Path(__file__).resolve().parents[1]
path=root/'assets/catalog.json'
items=json.loads(path.read_text(encoding='utf-8'))
candidates=['aqz-KE-bpKQ','TLkA0RELQ1g','eRsGyueVLvQ','M7lc1UVf-VE',
            'WhWc3b3KhnY','PVGeM40dABA','UXqq0ZvbOnk','_cMxraX_5RE',
            'yHioWLdgnMI','R6MlUcmOul8','Y-rmzh0PI3c','lqiN98z6Dak']
items=[c for c in items if c['kind']!='video' or c['uri'] in candidates]
report=[]
for index,video in enumerate(candidates):
    url='https://www.youtube.com/oembed?'+urllib.parse.urlencode({'url':f'https://www.youtube.com/watch?v={video}','format':'json'})
    try:
        metadata=json.load(urllib.request.urlopen(url,timeout=15))
        content=dict(id=f'youtube-{video}',kind='video',title=metadata['title'],source='YouTube',creator=metadata['author_name'],uri=video,image=metadata.get('thumbnail_url',''),summary='',tags=[['Thư giãn','Tập trung','Năng động'][index%3],'Đời sống'],category='',published=None)
        items=[c for c in items if c['id']!=content['id']]+[content]
        report.append({'id':video,'metadata':'verified oEmbed','playback':'not tested','source':url})
    except Exception as error:
        report.append({'id':video,'metadata':type(error).__name__,'playback':'not tested','source':url})
path.write_text(json.dumps(items,ensure_ascii=False,indent=2),encoding='utf-8')
(root/'assets/video-verification.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('oEmbed metadata verified:',sum(r['metadata']=='verified oEmbed' for r in report),'/',len(report))
