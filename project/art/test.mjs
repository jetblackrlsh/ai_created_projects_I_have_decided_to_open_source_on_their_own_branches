import {chromium} from './.orc-tools/playwright-core-1.66.1/index.mjs'
import fs from 'node:fs'
import {pathToFileURL} from 'node:url'
let b=await chromium.launch({executablePath:process.cwd()+'/.orc-tools/chrome-headless-shell-161.0.8219.4/chrome-headless-shell',args:['--enable-unsafe-webgpu','--use-webgpu-adapter=swiftshader','--enable-unsafe-swiftshader','--use-angle=swiftshader']})
let p=await b.newPage({viewport:{width:840,height:480}})
p.on('pageerror',e=>console.log(e.message.slice(0,240)))
p.on('console',m=>{if(m.type()==='error')console.log(m.text().slice(0,140))})
let file='project/index.html'
try{
await p.goto(pathToFileURL(process.cwd()+'/project/index.html').href)
await p.getByText('ENTER   /   STORY',{exact:true}).first().waitFor({timeout:20000})
await p.waitForTimeout(2500);await p.keyboard.press('a');await p.waitForTimeout(1300);console.log(await p.locator('body').innerText())
await p.getByText('DOUGH LIFT',{exact:true}).waitFor({timeout:12000})
console.log('Arcade start confirmed, movies',await p.locator('video').count())
await p.waitForTimeout(500);await p.keyboard.press('Enter')
await p.keyboard.down('Space')
await p.getByText('CHAIN  x1',{exact:true}).waitFor({timeout:26000})
await p.keyboard.up('Space')
console.log((await p.locator('body').innerText()).slice(0,200))
await p.keyboard.press('t')
await p.getByText('ENTER   /   STORY',{exact:true}).first().waitFor({timeout:12000})
await p.waitForTimeout(500);await p.keyboard.press('Enter')
await p.waitForSelector('video',{timeout:12000})
console.log('CC',await p.locator('video').evaluate(v=>[v.textTracks[0].mode,v.textTracks[0].cues.length]))
await p.getByText('CC ON',{exact:true}).click()
console.log('CC toggle',await p.locator('video').evaluate(v=>v.textTracks[0].mode))
await p.waitForFunction(()=>document.querySelector("video")?.currentTime>0.15,null,{timeout:9000});await p.keyboard.press("m");await p.waitForFunction(()=>document.querySelector("video")?.muted,null,{timeout:4000});console.log("Movie playing, mute passed");await p.keyboard.press("Enter");await p.waitForSelector("video",{state:"detached",timeout:6000});console.log("Skip passed");
}finally{await b.close()}
