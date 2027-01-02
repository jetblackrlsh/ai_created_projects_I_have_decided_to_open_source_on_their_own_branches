from pathlib import Path
import base64, json
html=Path('publish.html').read_text()
def replace(a,b):
 global html
 assert html.count(a)==1, (a,html.count(a))
 html=html.replace(a,b)
videos=[base64.b64encode(Path(f'cinema/chapter{i}.mp4').read_bytes()).decode() for i in range(7)]
def stamp(t):
 h,m,s=t.replace(',','.').split(':')
 return 3600*int(h)+60*int(m)+float(s)
lines=[]
for raw in Path('cinema/en.srt').read_text().strip().split('\n\n'):
 num,t,*words=raw.splitlines()
 start,end=map(stamp,t.split(' --> '))
 lines.append([start,end,'\n'.join(words)])
captions=[]
for row in json.loads(Path('art/media.json').read_text()):
 a,b=row['start']/24,row['end']/24
 captions.append([[max(0,x-a),min(y,b)-a,line] for x,y,line in lines if min(y,b)-max(x,a)>.08])
intro="""
  const films=FILMDATA;
  const subs=CAPTIONS;
  let cc=true;
  let best=0;
  try {best=Number(localStorage.getItem('half.sword.high.v1'))||0;}catch{}
  const record=document.createElement('aside');
  record.style.cssText='position:fixed;left:1.5vw;bottom:1.6vh;background:#0a0a1ce8;padding:.5em .85em;color:#ffcb6c;font:bold 1.8vmin monospace;letter-spacing:.1em;pointer-events:none;z-index:20';
  record.hidden=true;document.body.append(record);
  function scorecard(n){
    if(n.score>best){best=n.score;try{localStorage.setItem('half.sword.high.v1',String(best))}catch{}}
    record.hidden=!best || innerWidth/innerHeight<1.33;
    if(record.dataset.best!==String(best)){record.dataset.best=best;record.textContent='BEST  '+best}
  }
  let previous=0, movie=null;
  // Preserve title taps while WebGPU and the audio device finish waking up.
  let opening=true, startTap=0;
  window.addEventListener('keydown',e=>{
    if(!opening || movie || settings.open || e.repeat || e.metaKey || e.altKey || e.ctrlKey || e.target.id==='controls')return;
    settings.actions.forEach((a,k)=>{
      if((a.name==='begin'||a.name==='arcade') && a.keys.includes(e.code))startTap=1<<k;
    });
  },true);
  const panel=document.createElement('div');
  panel.style.cssText='display:none;position:fixed;inset:0;z-index:2147483647;background:#080714;color:#fff';
  document.body.append(panel);
  const skipFilm=()=>{
    if(!movie)return;
    movie.pause();movie.removeAttribute('src');movie.load();
    panel.replaceChildren();panel.style.display='none';
    movie=null;releaseAll();keys.clear();taps.clear();last=null;owed=0;
  };
  window.addEventListener('keydown',e=>{
    if(!movie || e.code==='KeyM')return;
    if(!e.repeat&&e.code==='KeyP'){movie.paused?movie.play():movie.pause()}
    if(!e.repeat&&e.code==='KeyC')panel.lastChild.click();
    e.stopImmediatePropagation();e.preventDefault();
    if(!e.repeat && ['Enter','Escape','Space'].includes(e.code))skipFilm();
  },true);
  function cinema(id){
    if(previous===id)return false;
    previous=id;
    if(!id)return false;
    const v=document.createElement('video');
    v.style.cssText='display:block;width:100%;height:100%;object-fit:contain';
    v.playsInline=true;v.muted=!!sound?.off;
    v.src='data:video/mp4;base64,'+films[id-1];
    const b=document.createElement('button');
    b.style.cssText='position:absolute;bottom:3%;right:2%;background:#11132bde;border:1px solid #ffbc59;color:#ffbc59;padding:9px 15px;border-radius:6px;font:600 14px system-ui;cursor:pointer';
    b.textContent='Skip  ↵';
    b.onclick=skipFilm;
    v.onended=skipFilm;
    v.onerror=()=>{if(movie===v) b.textContent='Video unavailable • Continue ↵'};
    v.onclick=()=>v.paused?v.play():v.pause();v.onpause=()=>{if(movie===v&&!v.ended)b.textContent='Paused • Tap video or P to resume / Skip ↵'};v.onplay=()=>b.textContent='Skip  ↵';
    const ccButton=b.cloneNode();
    ccButton.style.cssText+=';right:auto;left:2%';
    ccButton.textContent=cc?'CC ON':'CC OFF';
    const track=v.addTextTrack('captions','English','en');
    for(const [from,to,words] of subs[id-1])track.addCue(new VTTCue(from,to,words));
    track.mode=cc?'showing':'hidden';
    ccButton.onclick=()=>{cc=!cc;track.mode=cc?'showing':'hidden';ccButton.textContent=cc?'CC ON':'CC OFF'};
    const muteBtn=b.cloneNode();muteBtn.style.cssText+=';bottom:auto;top:3%';muteBtn.textContent=sound?.off?'Sound':'Mute';muteBtn.onclick=()=>{audio.click();muteBtn.textContent=sound?.off?'Sound':'Mute'};panel.append(v,b,muteBtn,ccButton);panel.style.display='block';movie=v;
    v.play().catch(()=>{if(movie===v)b.textContent='Click movie to play  /  Enter to skip'});
    return true;
  }
""".replace("FILMDATA",json.dumps(videos)).replace("CAPTIONS",json.dumps(captions))
intro+=Path("art/controls.js").read_text()

replace("const drawn = paint(owed);","const drawn = paint(owed);")
replace("Math.round(innerHeight * scale)","Math.round(viewH() * scale)")
replace("words.show(game.words(), innerWidth, innerHeight);","words.show(game.words(), innerWidth, viewH());")
replace("Math.min(devicePixelRatio || 1, 2), width", "Math.min(devicePixelRatio || 1, 1.5,1152/innerWidth), width")
replace('const frame = (now) => {',intro+'const frame = (now) => {')
replace('if (settings.open) { requestAnimationFrame(frame); return; }','audio.textContent=sound?.off?"Sound":"Mute";if(locked){last=null;owed=0;requestAnimationFrame(frame);return;}if(movie){movie.muted=!!sound?.off;last=null;owed=0;requestAnimationFrame(frame);return;} if (settings.open) { requestAnimationFrame(frame); return; }')
replace("!ownsM() && s.used && e.code === 'KeyM'", "!ownsM() && e.code === 'KeyM'")
replace('game.step({ held, ...bound, wheel });','if(opening && startTap){held|=startTap;startTap=0;} held|=controlsMask(); game.step({ held, ...bound, wheel });')
spot='sound?.hear(game.heard, game.steps, () => game.camera());'
replace(spot,spot+' const values=game.numbers();opening=values.state==="menu";scorecard(values);layout(values);explain(values); if(cinema(Number(values.reel))){keys.clear();taps.clear();owed=0;last=null;break;}')
out=Path('index.html')
out.write_text(html)
print(out,out.stat().st_size)

