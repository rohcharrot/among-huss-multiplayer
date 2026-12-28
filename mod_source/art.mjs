// cuts the mario sheet, paints the retro tiles, puts the casino background together, makes the 8 bit sounds
import fs from 'fs'; import zlib from 'zlib'; import {execFileSync as run} from 'child_process';
process.chdir('.');
const FF='C:/ytdl/ffmpeg.exe';
const load=(f,w,h,vf)=>({w,h,d:run(FF,['-loglevel','error','-i',f,...(vf?['-vf',vf]:[]),'-frames:v','1','-f','rawvideo','-pix_fmt','rgba','-'],{maxBuffer:1e8})});
const img=(w,h)=>({w,h,d:Buffer.alloc(w*h*4)});
const crcT=[...Array(256)].map((_,n)=>{for(let k=0;k<8;k++)n=n&1?0xEDB88320^(n>>>1):n>>>1;return n>>>0});
const crc=b=>{let c=~0;for(const x of b)c=crcT[(c^x)&255]^(c>>>8);return ~c>>>0};
const save=(f,i)=>{const raw=Buffer.alloc((i.w*4+1)*i.h);for(let y=0;y<i.h;y++)i.d.copy(raw,y*(i.w*4+1)+1,y*i.w*4,(y+1)*i.w*4);
 const ch=(t,d)=>{const b=Buffer.concat([Buffer.from(t),d]),l=Buffer.alloc(4),c=Buffer.alloc(4);l.writeUInt32BE(d.length);c.writeUInt32BE(crc(b));return Buffer.concat([l,b,c])};
 const h=Buffer.alloc(13);h.writeUInt32BE(i.w,0);h.writeUInt32BE(i.h,4);h.set([8,6,0,0,0],8);
 fs.writeFileSync(f,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch('IHDR',h),ch('IDAT',zlib.deflateSync(raw)),ch('IEND',Buffer.alloc(0))]))};
const get=(i,x,y)=>i.d.subarray((y*i.w+x)*4,(y*i.w+x)*4+4);
const put=(i,x,y,c)=>{if(x>=0&&y>=0&&x<i.w&&y<i.h)i.d.set(c,(y*i.w+x)*4)};
const hex=s=>[1,3,5].map(k=>parseInt(s.slice(k,k+2),16)).concat(255);

// ---- mario: [x1,y1,x2,y2] on the sheet, trimmed and put on a 24x32 cell, feet at the bottom
const S=load('ref/smb_sheet.png',320,419);
const green=p=>p[3]<128||(p[0]<40&&p[1]>220&&p[2]<40);
const small=[[7,1,22,20],[22,1,37,20],[37,1,54,20],[57,1,71,20],[72,1,87,20],[87,1,105,20],[105,1,123,20]];
const big=[[6,40,25,74],[25,40,45,74],[45,40,63,74],[64,40,81,74],[81,40,100,74],[101,40,119,74],[120,40,138,74],[140,40,157,74]];
const fire=[[4,110,23,144],[24,110,42,144],[43,110,61,144],[62,110,78,144],[79,110,98,144],[99,110,117,144],[119,110,135,144],[138,110,154,144]];
const items=[[0,355,18,373],null,[289,291,305,309],[149,2,159,12],[148,13,158,22],[128,3,146,21]];
const cells=[...small,...big,...fire,...items];
const M=img(24*cells.length,32);
const stamp=(r,cell,bottom)=>{let a=1e9,b=-1,c=1e9,d=-1;for(let y=r[1];y<r[3];y++)for(let x=r[0];x<r[2];x++)if(!green(get(S,x,y))){a=Math.min(a,x);b=Math.max(b,x);c=Math.min(c,y);d=Math.max(d,y)}
 const w=b-a+1,ox=cell*24+Math.floor((24-w)/2);for(let y=c;y<=d;y++)for(let x=a;x<=b;x++){const p=get(S,x,y);if(!green(p))put(M,ox+x-a,bottom-(d-y),[p[0],p[1],p[2],255])}return [w,d-c+1]};
const sizes=cells.map((r,i)=>r?stamp(r,i,31).join('x'):'-');
stamp([127,364,144,374],22+2,31);stamp([145,355,163,365],22+2,23);   // fire flower: leaves, then the head
console.log('mario frames',cells.length,sizes.join(' '));
save('mod/mario.png',M);

// ---- tiles 16x16
const pal={a:hex('#C84C0C'),w:hex('#FCBCB0'),k:hex('#000000'),y:hex('#FC9838'),o:hex('#C84C0C'),' ':[0,0,0,0]};
const T=[`awwwwwwwwkawwwwa
waaaaaaaakwaaaak
waaaaaaaakwaaaak
waaaaaaaakwaaaak
waaaaaaaakwkaaak
waaaaaaaakakkkka
waaaaaaaakwwwwwk
waaaaaaaakwaaaak
waaaaaaaakwaaaak
waaaaaaaakwaaaak
kkaaaaaakwaaaaak
wwkkaaaakwaaaaak
waawkkkkwaaaaaak
waaawwwkwaaaaaak
waaaaaakwaaaaakk
akkkkkkakkkkkkka`,` oooooooooooooo
oyyyyyyyyyyyyyyk
oykyyyyyyyyyykyk
oyyyyoooooyyyyyk
oyyyookkkookyyyk
oyyyookyyookyyyk
oyyyookyyookyyyk
oyyyykkyoookyyyk
oyyyyyyookkkyyyk
oyyyyyyookyyyyyk
oyyyyyyykkyyyyyk
oyyyyyyooyyyyyyk
oyyyyyyookyyyyyk
oykyyyyykkyyykyk
oyyyyyyyyyyyyyyk
kkkkkkkkkkkkkkkk`,` kkkkkkkkkkkkkk
kaaaaaaaaaaaaaak
kakaaaaaaaaaakak
${'kaaaaaaaaaaaaaak\n'.repeat(10)}kakaaaaaaaaaakak
kaaaaaaaaaaaaaak
 kkkkkkkkkkkkkk `,`wwwwwwwwwwwwwwww
aaaaaaakaaaaaaak
aaaaaaakaaaaaaak
kkkkkkkkkkkkkkkk
aaakaaaaaaakaaaa
aaakaaaaaaakaaaa
aaakaaaaaaakaaaa
kkkkkkkkkkkkkkkk
aaaaaaakaaaaaaak
aaaaaaakaaaaaaak
aaaaaaakaaaaaaak
kkkkkkkkkkkkkkkk
aaakaaaaaaakaaaa
aaakaaaaaaakaaaa
aaakaaaaaaakaaaa
kkkkkkkkkkkkkkkk`].map(t=>t.split('\n'));
const TI=img(64,16);T.forEach((t,i)=>{if(t.length!==16)throw 'tile '+i+' '+t.length;t.forEach((r,y)=>[...r].forEach((c,x)=>put(TI,i*16+x,y,pal[c])))});
save('mod/tiles.png',TI);
// ---- cloud, bush, hill on 80x40 cells, hard pixels with a black outline
const D=img(240,40);
const blob=(cell,cs,floor,fill,shade)=>{const inn=(x,y)=>y<=floor&&cs.some(([a,b,r])=>(x-a)**2+(y-b)**2<=r*r);
 for(let y=0;y<40;y++)for(let x=0;x<80;x++){if(inn(x,y)){const sh=!inn(x+2,y+3)&&inn(x+1,y+1);put(D,cell*80+x,y,sh?shade:fill)}else if(inn(x+1,y)||inn(x-1,y)||inn(x,y+1)||inn(x,y-1))put(D,cell*80+x,y,[0,0,0,255])}};
blob(0,[[24,24,9],[40,17,13],[56,24,9],[40,26,10]],33,hex('#FCFCFC'),hex('#3CBCFC'));
blob(1,[[24,36,9],[40,30,12],[56,36,9]],39,hex('#B8F818'),hex('#00A800'));
for(let y=4;y<40;y++)for(let x=0;x<80;x++){const e=Math.abs(x-39.5)-(y<9?(y-4)*1.6+2:(y+1));if(e<=0)put(D,160+x,y,(e>-1.2||y===4)?[0,0,0,255]:([[34,16],[46,20],[30,27],[52,30]].some(([a,b])=>(x-a)**2/3+(y-b)**2/9<1)?[0,0,0,255]:hex('#00A800')))}
save('mod/deco.png',D);

// ---- casino: his screenshot has the sharp table, the wiki one has the wall behind him
const A=load('ref/kd_shot.png',1200,720);
const probe=load('ref/kd/DiceBattlefield.png',350,250);let t=0;while(t<125&&get(probe,175,t)[3]<200)t++;let e=249;while(e>125&&get(probe,175,e)[3]<200)e--;
const CH=e-t+1;console.log('casino rows',t,e);
// LOW and HIGH signs are at x .30/.70, 180 FOR 1 at y .61 on the small one
const sc=(883-317)/(350*(.701-.301)),W2=Math.round(350*sc),H2=Math.round(CH*sc);
const B=load('ref/kd/DiceBattlefield.png',W2,H2,`crop=350:${CH}:0:${t},scale=${W2}:${H2}:flags=lanczos`);
const bx=Math.round(W2/2-600),by=Math.round(H2*.61-411);console.log('scale',sc.toFixed(2),W2,H2,'offset',bx,by);
const C=img(1200,720);const sm=(a,b,v)=>{v=Math.max(0,Math.min(1,(v-a)/(b-a)));return v*v*(3-2*v)};
for(let y=0;y<720;y++)for(let x=0;x<1200;x++){
 // 1 = keep his screenshot. everything he or cuphead covers comes from the other one
 let k=sm(408,428,y);const cup=Math.max(0,1-sm(0,16,Math.max(505-x,x-662,476-y,y-690,0)));k*=1-cup;
 if(y<428){const side=Math.max((1-sm(8,26,x)),sm(1140,1160,x));k=Math.max(k,side);if(y>280)k=Math.max(k,sm(280,292,y)*Math.max(sm(196,206,x)*(1-sm(396,408,x)),sm(800,812,x)*(1-sm(960,972,x))))}
 const p=get(A,x,y),q=get(B,Math.max(0,Math.min(W2-1,x+bx)),Math.max(0,Math.min(H2-1,y+by)));
 put(C,x,y,[0,1,2].map(i=>Math.round(p[i]*k+q[i]*(1-k))).concat(255));}
save('mod/casino.png',C);

// ---- 8 bit sounds
const SR=22050;const tone=(name,parts,noise)=>{const out=[];let ph=0;for(const [f1,f2,len,vol,duty] of parts){const n=Math.round(len*SR);for(let i=0;i<n;i++){const f=f1+(f2-f1)*i/n;ph=(ph+f/SR)%1;const env=Math.min(1,(n-i)/(SR*.012));out.push(f1?((ph<(duty||.25)?1:-1)*vol*env):0)}}
 const b=Buffer.alloc(44+out.length*2);b.write('RIFF',0);b.writeUInt32LE(36+out.length*2,4);b.write('WAVEfmt ',8);b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(1,22);b.writeUInt32LE(SR,24);b.writeUInt32LE(SR*2,28);b.writeUInt16LE(2,32);b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(out.length*2,40);out.forEach((v,i)=>b.writeInt16LE(Math.round(v*9000),44+i*2));
 fs.writeFileSync('work/t.wav',b);run(FF,['-y','-loglevel','error','-i','work/t.wav','-ac','1','-c:a','libvorbis','-q:a','4','mod/'+name+'.ogg'])};
tone('snd_m_jump',[[330,300,.03,.8],[300,760,.24,.8]]);
tone('snd_m_stomp',[[700,1100,.04,.9],[1100,180,.09,.9]]);
tone('snd_m_bump',[[170,70,.12,1,.5]]);
tone('snd_m_hurt',[[620,300,.07,.9],[520,240,.07,.9],[620,300,.07,.9],[520,200,.1,.9]]);
tone('snd_m_grow',[392,494,587,784,988,1175,880,1109,1319].map(f=>[f,f,.055,.8]));
tone('snd_m_fire',[[900,420,.07,.8]]);
tone('snd_m_dead',[[988,988,.09,.8],[0,0,.05,0],[1397,1397,.1,.8],[1175,1175,.1,.8],[1047,1047,.1,.8],[784,784,.13,.8],[659,659,.13,.8],[523,523,.25,.8]]);
const kd=(a,b)=>fs.copyFileSync('ref/kd/'+a,'mod/'+b);
kd('Kingdice_intro.ogg','snd_kd_intro.ogg');kd('Kingdice_death_001.ogg','snd_kd_death.ogg');
[1,2,3].forEach(i=>kd(`SFX_level_dice_palace_main_king_dice_attack_vox_0${i}.ogg`,`snd_kd_go${i}.ogg`));
[1,2,3,4].forEach(i=>kd(`Kingdice_laugh_00${i}.ogg`,`snd_kd_laugh${i}.ogg`));
const pic=(a,b)=>kd(`Boss-battle-kingdice-${a}.png`,b);
pic('clap_(40)','kd_idle.png');pic('clap_(26)','kd_clap.png');pic('attackright_(13)','kd_attack.png');pic('defeat_(1)','kd_defeat.png');pic('intro_(34)','kd_intro.png');
pic('clubcards_(15)','kd_c0.png');pic('diamondcards_(15)','kd_c1.png');pic('spadecards_(15)','kd_c2.png');pic('heartcards_(15)','kd_c3.png');
fs.rmSync('mod/king_dice.png',{force:true});
run(FF,['-y','-loglevel','error','-f','lavfi','-i','color=c=0x5C94FC:s=1392x360','-i','mod/mario.png','-i','mod/tiles.png','-i','mod/deco.png','-filter_complex','[1]scale=1392:-1:flags=neighbor[a];[2]scale=512:-1:flags=neighbor[b];[3]scale=720:-1:flags=neighbor[c];[0][a]overlay=0:10[x];[x][b]overlay=10:120[y];[y][c]overlay=600:120','-frames:v','1','work/mario_check.png']);

// ---- his pointing hand: the checkerboard is painted in, so take it out from the outside
{const H=load('hand_src.png',800,800);const out=new Uint8Array(640000),q=[];
const bg=(x,y)=>{const p=get(H,x,y);return Math.min(p[0],p[1],p[2])>95&&Math.max(p[0],p[1],p[2])-Math.min(p[0],p[1],p[2])<30};
for(let i=0;i<800;i++)q.push([i,0],[i,799],[0,i],[799,i]);
while(q.length){const [x,y]=q.pop();if(x<0||y<0||x>799||y>799||out[y*800+x]||!bg(x,y))continue;out[y*800+x]=1;q.push([x+1,y],[x-1,y],[x,y+1],[x,y-1])}
const O=img(204,114);for(let y=0;y<114;y++)for(let x=0;x<204;x++){let r=0,g=0,b=0,a=0;for(let j=0;j<3;j++)for(let i=0;i<3;i++){const X=94+x*3+i,Y=229+y*3+j;if(out[Y*800+X])continue;const p=get(H,X,Y);r+=p[0];g+=p[1];b+=p[2];a++}if(a)put(O,x,y,[r/a,g/a,b/a,a*255/9].map(Math.round))}
save('mod/hand.png',O);}
