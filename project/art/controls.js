  const toolbar=document.createElement('div'), dock=document.createElement('div');
  toolbar.id='toolrow';dock.id='pad';document.body.append(dock,toolbar);
  const style=document.createElement('style');
  style.textContent=`
    html,body{background:#0b0b1b;overscroll-behavior:none;touch-action:none;-webkit-user-select:none;user-select:none}
    #pad,#toolrow{position:fixed;z-index:25;display:flex;justify-content:center;align-items:center;gap:8px;left:0;right:0;pointer-events:none;bottom:max(1.4vh,env(safe-area-inset-bottom))}
    #toolrow{left:auto;right:max(1vw,env(safe-area-inset-right));top:1vh;bottom:auto;flex-direction:column}
    #pad button,#toolrow button{pointer-events:auto;color:#ffedc7;font:bold clamp(14px,2vmin,18px) system-ui;border:1px solid #ffc76194;box-shadow:0 3px 0 #3a0c6f;border-radius:10px;letter-spacing:.04em;min-height:44px;min-width:48px;touch-action:none;cursor:pointer;background:#1c1731ee}
    #pad button{height:clamp(44px,9vh,64px);min-width:min(24vw,170px);padding:0 15px;background:#6324aa}
    #pad button:active,#pad button.live,#toolrow button:active{background:#ffcf54;color:#151325}
    #toolrow button{font-size:13px}
    #controls{display:none!important}
    @media(max-aspect-ratio:13/10){canvas,#words{top:14%!important;height:min(82vw,73vh)!important}
    #toolrow{flex-direction:row;left:2vw;right:2vw;top:max(2vh,env(safe-area-inset-top))}
    #pad{bottom:max(4vh,env(safe-area-inset-bottom))} #pad button{min-width:26vw}
    #words .text{font-weight:700}}
    @media(max-height:420px){#pad{bottom:1.4vh}#pad button{height:44px}#toolrow{gap:4px}}
  `;document.head.append(style);
  const viewH=()=>innerWidth/innerHeight<1.30?Math.min(innerWidth*.82,innerHeight*.73):innerHeight;
  let pending=0,locked=false,lastLayout='',playingTouch=new Map(),nState={state:'menu'};
  function releaseAll(){playingTouch.clear();pending=0;keys.clear();taps.clear();dock.querySelectorAll('button').forEach(x=>x.classList.remove('live'))}
  const toggle=()=>{locked=!locked;releaseAll();pause.textContent=locked?'Resume':'Pause';last=null;owed=0};
  const tool=(name,f)=>{const el=document.createElement('button');el.textContent=name;toolbar.append(el);el.onclick=()=>{f();el.blur()};return el};
  const pause=tool('Pause',toggle);
  tool('Retry',()=>{if(locked)toggle();pending|=4});
  tool('Title',()=>{if(locked)toggle();pending|=8});
  const audio=tool('Mute',()=>{window.dispatchEvent(new KeyboardEvent('keydown',{code:'KeyM',key:'m',bubbles:true}));window.dispatchEvent(new KeyboardEvent('keyup',{code:'KeyM',key:'m',bubbles:true}))});
  function layout(n){
   nState=n;
   dock.dataset.state=JSON.stringify(n);
   const id=n.state+'-'+n.level+'-'+n.ready;
   if(lastLayout===id)return;
   lastLayout=id;playingTouch.clear();pending=0;dock.replaceChildren();
   const items=n.state==='menu'||n.state==='won'?[[0,'Story'],[1,'Arcade']]:n.state==='lost'?[[0,'Retry fight']]:n.ready?[[0,'Play']]:n.level===1||n.level===4?[[4,'◀'],[5,'▶'],[6,n.level===1?'Cut':'Counter']]:n.level===2?[[6,'Hold / release']]:n.level===3?[[6,'Juice / Light'],[7,'Star']]:n.level===5?[[5,'Run'],[7,'Jump'],[6,'Light']]:[[4,'◀'],[7,'Tree'],[6,'Pick / Toss']];
   for(const [i,name] of items){
    const b=document.createElement('button');b.textContent=name;dock.append(b);
    b.onpointerdown=e=>{e.preventDefault();if(locked||movie)return;b.setPointerCapture(e.pointerId);playingTouch.set(e.pointerId,1<<i);b.classList.add('live');pending|=1<<i};
    b.onlostpointercapture=b.onpointerup=b.onpointercancel=e=>{playingTouch.delete(e.pointerId);b.classList.remove('live')};
   }
  }
  layout(nState);
  window.addEventListener('keydown',e=>{if(movie||settings.open||e.repeat)return;if(e.code==='KeyP'||e.code==='Escape'){e.preventDefault();toggle()}},true);
  window.addEventListener('blur',()=>{releaseAll();if(movie)movie.pause();else if(!locked&&nState.state==='playing'&&!nState.ready)toggle()});
  const controlsMask=()=>{let bits=pending;pending=0;for(const v of playingTouch.values())bits|=v;return bits};
  const coaching=document.createElement('section');coaching.id='coach';document.body.append(coaching);
  style.textContent+=`
    #coach{display:none}
    @media(max-aspect-ratio:13/10) and (min-height:570px){
     #coach{display:block;position:fixed;pointer-events:none;left:6%;right:6%;top:calc(15% + min(82vw,73vh));font:500 clamp(14px,2vh,18px)/1.38 system-ui;color:#eee8ff;text-align:center}
     #coach b{display:block;color:#ffce61;text-transform:uppercase;font-size:1.15em;letter-spacing:.05em;margin:.58em 0}
    }
    @media(min-aspect-ratio:3/4){#coach{display:none}}
    @media(max-aspect-ratio:13/10) and (min-aspect-ratio:3/4){canvas,#words{top:12%!important;height:min(82vw,68vh)!important}}
  `;
  function explain(n){
   const info=n.state==='menu'?['Half a Sword','Story includes the Blizzard Cut. Arcade skips the film. Both contain bright impacts.']:n.state==='won'?['Creative wins','Orange is back. The headache is gone. Dad makes AI videos too, and Jet has a new game.']:n.state==='lost'?['Dream interrupted','Retry this chapter. Your score from earlier chapters is safe.']:[
   ['Amethyst','Jet came to the ice to cure a headache. Cut when the Yeti enters your ring. Get close for bonus points.'],
   ['One swing','Thirty Yetis are charging. Hold until full, then let go before they reach you.'],
   ['Disco ball','Tap Juice, tap Star, then hold Light. Green Jet will complete the attack.'],
   ['Mother of All Yetis','She crushed Orange. Step clear of red, stop close by and counter as the fist lands.'],
   ['Half a sword','Hold Run. Jump on the mint strip while running. Hold Light in the air to finish your broken sword.'],
   ['A new Orange','Summon the tree. Go left, pick a fresh fruit, then toss on gold to give Orange a body.']][n.level-1];
   const key=info[0]+info[1];if(coaching.dataset.key!==key){coaching.dataset.key=key;coaching.innerHTML='<b>'+info[0]+'</b>'+info[1]}
  }
