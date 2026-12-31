from pathlib import Path
import base64, json
html=Path('publish.html').read_text()
def replace(a,b):
 global html
 assert html.count(a)==1, (a,html.count(a))
 html=html.replace(a,b)
videos=[base64.b64encode(Path(f'cinema/chapter{i}.mp4').read_bytes()).decode() for i in range(5)]
intro="""
  const films=FILMDATA;
  let previous=0, movie=null;
  const panel=document.createElement('div');
  panel.style.cssText='display:none;position:fixed;inset:0;z-index:2147483647;background:#080714;color:#fff';
  document.body.append(panel);
  const skipFilm=()=>{
    if(!movie)return;
    movie.pause();movie.removeAttribute('src');movie.load();
    panel.replaceChildren();panel.style.display='none';
    movie=null;keys.clear();taps.clear();last=null;owed=0;
  };
  window.addEventListener('keydown',e=>{
    if(!movie || e.code==='KeyM')return;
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
    b.style.cssText='position:absolute;bottom:3%;right:2%;background:#11132bde;border:1px solid #77fada;color:#77fada;padding:9px 15px;border-radius:6px;font:600 14px system-ui;cursor:pointer';
    b.textContent='Skip  ↵';
    b.onclick=skipFilm;
    v.onended=skipFilm;
    v.onerror=()=>{if(movie===v) b.textContent='Video unavailable • Continue ↵'};
    v.onclick=()=>v.paused?v.play():v.pause();
    panel.append(v,b);panel.style.display='block';movie=v;
    v.play().catch(()=>{if(movie===v)b.textContent='Click movie to play  /  Enter to skip'});
    return true;
  }
""".replace("FILMDATA",json.dumps(videos))
replace('const frame = (now) => {',intro+'const frame = (now) => {')
replace('if (settings.open) { requestAnimationFrame(frame); return; }','if(movie){movie.muted=!!sound?.off;last=null;owed=0;requestAnimationFrame(frame);return;} if (settings.open) { requestAnimationFrame(frame); return; }')
replace("!ownsM() && s.used && e.code === 'KeyM'", "!ownsM() && e.code === 'KeyM'")
spot='sound?.hear(game.heard, game.steps, () => game.camera());'
replace(spot,spot+' if(cinema(Number(game.numbers().reel))){keys.clear();taps.clear();owed=0;last=null;break;}')
out=Path('rebuilt.html')
out.write_text(html)
print(out,out.stat().st_size)

