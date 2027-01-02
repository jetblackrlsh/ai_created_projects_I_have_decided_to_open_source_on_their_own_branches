// Render once per presented frame, even when several simulation ticks are batched.
const direct=(()=>{
 const ink=document.createElement('canvas'), ctx=ink.getContext('2d');
 ink.id='kinetics'; ink.style.pointerEvents='none';canvas.after(ink);
 const reduce=matchMedia('(prefers-reduced-motion: reduce)');
 let previous='',active=false;
 return n=>{
  if(active){ctx.clearRect(0,0,ink.width,ink.height);canvas.style.filter='';active=false}
  if(n.state!=='playing'||n.ready||movie||reduce.matches){previous='';return}
  const {level:l,action:a,phase:p,hits:h,flash:f,clear:c}=n;
  const slam=(l>=3&&c>0)||(l===4&&n.good&&p===23);
  const event=slam?'slam'+l:'',snap=event&&previous!==event;
  previous=event;
  const slip=l===1?Math.max(0,1-Math.abs(102-p)/21):0;
  const vault=l===5?n.charge/150:0;
  const launch=l===4&&n.good&&p<50?Math.sin(p*Math.PI/50):0;
  const hit=slam?Math.max(0,(c-39)/33):Math.min(1,f/14);
  const speed=Math.max(slip,vault*.75,launch,hit);
  if(!(speed>0))return;
  active=true;
  if(snap)canvas.style.filter='grayscale(1) contrast(4.2) brightness(1.42)';
  else canvas.style.filter='saturate('+(1+speed*.62)+') contrast('+(1+speed*.18)+')';
  const w=canvas.width,H=canvas.height;
  if(ink.width!==w||ink.height!==H){ink.width=w;ink.height=H}
  ctx.save();ctx.scale(w,H);ctx.translate(.5,slam&&l===2?.7:.53);
  const color=slam||launch?'255,118,37':'87,210,255';
  const grad=ctx.createRadialGradient(0,0,.24,0,0,.66);
  grad.addColorStop(0,'transparent');grad.addColorStop(1,'rgba('+color+','+speed*.38+')');
  ctx.fillStyle=grad;ctx.fillRect(-1,-1,2,2);
  const tick=p+a+h*3-c;
  for(let i=0;i<79;i++){
   const angle=i*2.39996, r=.56+Math.sin(i*7+tick*.12)*.12-speed*(slam?.22:.13);
   ctx.save();ctx.rotate(angle);ctx.globalAlpha=speed*(.22+.53*(i%5)/5);
   ctx.fillStyle=snap&&i%2?'black':i%3?'white':'rgb('+color+')';
   ctx.beginPath();ctx.moveTo(r,0);ctx.lineTo(.91,-.002);ctx.lineTo(.91,i%4?.005:.013);ctx.fill();ctx.restore()
  }
  ctx.restore();
 }
})();
