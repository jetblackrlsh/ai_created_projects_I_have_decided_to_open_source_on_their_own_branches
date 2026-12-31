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
let watch=async str=>{await p.getByText(str,{exact:true}).first().waitFor({timeout:21000});console.log(str)}
let key=k=>p.keyboard.press(k)
await key('5');await watch('SKYFALL');await key('Enter')
await watch('BLAST   /   TOP')
await key('w');await p.keyboard.down('Space')
await watch('DEBRIS   /   LEAVE TOP')
await key('s')
await watch('BLAST   /   LOW')
await key('s')
await watch('DEBRIS   /   LEAVE LOW')
await p.keyboard.up('Space');await key('w')
await p.keyboard.down('j')
await watch('CHARGING')
await watch('PODS  5/20')
await p.keyboard.up('j')
console.log(await p.locator('body').innerText())
await key('r')
await watch('PODS  0/20')
console.log('Skyfall retry passed')
}finally{await b.close()}
