"""Generate original audio fixtures and a catalog. No third-party audio is copied."""
from pathlib import Path
import array
import json
import math
import wave

root=Path(__file__).resolve().parents[1]
out=root/'assets/audio'
out.mkdir(parents=True,exist_ok=True)
titles=['Một khoảng bình yên','Chiều nhẹ tênh','Mây qua cửa sổ','Gió bên hiên',
        'Góc học chiều mưa','Trang sách mới','Một việc mỗi lúc','Dòng chảy êm',
        'Bước ra phố','Nắng lên rồi','Sau giờ học','Ngày đang mở']
catalog=[]
for index,title in enumerate(titles):
    rate=22050
    seconds=24
    mood=['Thư giãn','Tập trung','Năng động'][index//4]
    samples=array.array('h')
    bpm=[65,76,108][index//4]
    beat=60/bpm
    scale=[0,4,7,11,7,4,2,7]
    base=48+index%4*2
    for n in range(rate*seconds):
        t=n/rate
        note=int(t/beat)%len(scale)
        local=t%beat
        frequency=440*2**((base+scale[note]-69)/12)
        env=(1-math.exp(-local*25))*math.exp(-local*3)
        melody=math.sin(2*math.pi*frequency*t)+.18*math.sin(2*math.pi*frequency*2*t)
        pad=.13*math.sin(2*math.pi*(frequency/2)*t)
        fade=min(1,t/1.5,(seconds-t)/1.5)
        samples.append(int(max(-1,min(1,(melody*env*.27+pad)*fade))*32767))
    file=f'chill_{index+1:02d}.wav'
    with wave.open(str(out/file),'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes(samples.tobytes())
    catalog.append(dict(id=f'audio-{index+1:02d}',kind='audio',title=title,source='ChillHub Originals',creator='ChillHub · tổng hợp giai điệu',uri=f'assets/audio/{file}',image='',summary='',tags=[mood,'Âm nhạc'],category='',published=None))

# Seed IDs from public YouTube examples / Blender films. Metadata and embedding
# availability must be checked before a presentation; do not imply they were tested.
videos=[('aqz-KE-bpKQ','Big Buck Bunny','Blender'),('TLkA0RELQ1g','Elephants Dream','Blender'),
        ('eRsGyueVLvQ','Sintel','Blender'),('M7lc1UVf-VE','YouTube IFrame API demo','YouTube Developers')]
for index,(video,title,creator) in enumerate(videos):
    catalog.append(dict(id=f'youtube-{video}',kind='video',title=title,source='YouTube',creator=creator,uri=video,image=f'https://i.ytimg.com/vi/{video}/hqdefault.jpg',summary='',tags=[['Thư giãn','Tập trung','Năng động'][index%3],'Đời sống'],category='',published=None))
(root/'assets/catalog.json').write_text(json.dumps(catalog,ensure_ascii=False,indent=2),encoding='utf-8')
print(f'Created {len(titles)} original WAV tracks and {len(videos)} seed videos.')
