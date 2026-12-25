const sharp=require('../build/icon-tools/node_modules/sharp');
const fs=require('node:fs');
const svg=fs.readFileSync('assets/opora.svg','utf8');
const adaptive=svg.replace(/<rect [^>]+\/>/,'').replace('<g id="mark">','<g transform="translate(205 205) scale(.6)">');
const render=(n,src=svg)=>sharp(Buffer.from(src)).resize(n,n);
(async()=>{
 await render(1024).removeAlpha().png().toFile('assets/opora.png');
 for(const [d,n] of Object.entries({mdpi:48,hdpi:72,xhdpi:96,xxhdpi:144,xxxhdpi:192})){
  const path='android/app/src/main/res/mipmap-'+d+'/';
  await render(n).png().toFile(path+'ic_launcher.png');
  await render(n*2.25,adaptive).png().toFile(path+'opora_foreground.png');
 }
 const ios='ios/Runner/Assets.xcassets/AppIcon.appiconset/';
 for(const p of fs.readdirSync(ios)){
  const m=p.match(/Icon-App-([\d.]+)x.*@(\d)x.png/);
  if(m)await render(+m[1]*+m[2]).removeAlpha().png().toFile(ios+p);
 }
 const sizes=[16,24,32,48,64,128,256],head=Buffer.alloc(6+16*sizes.length);
 head.writeUInt16LE(1,2);head.writeUInt16LE(sizes.length,4);
 let offset=head.length;const pieces=[head];
 for(const [i,n] of sizes.entries()){
  const data=await render(n).png().toBuffer(),ix=6+i*16;
  head[ix]=head[ix+1]=n%256;head.writeUInt16LE(1,ix+4);head.writeUInt16LE(32,ix+6);
  head.writeUInt32LE(data.length,ix+8);head.writeUInt32LE(offset,ix+12);offset+=data.length;pieces.push(data);
 }
 fs.writeFileSync('windows/runner/resources/app_icon.ico',Buffer.concat(pieces));
})();
