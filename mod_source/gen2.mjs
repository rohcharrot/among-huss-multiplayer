import fs from 'fs';
const S=768/974,OX=(1366-1200*S)/2,X=x=>OX+x*S,Y=y=>y*S;
// lines along the floor edges, in pixels of the picture
const W=[];const L=(...p)=>{for(let i=0;i+3<p.length;i+=2)W.push([p[i],p[i+1],p[i+2],p[i+3]])};
L(174,853,22,853,22,617,347,617,347,853,274,853,274,872,678,872);           // launchpad + lobby top
L(174,853,174,928,462,928,462,917,848,917,848,804,748,804);                    // lobby bottom, medbay
L(748,783,848,783,848,692,748,692);                                            // comms
L(748,671,748,722);L(748,754,748,831);L(748,864,748,917);
L(677,872,677,754);L(677,722,677,632,722,632,836,517,836,368);               // hall left, up to the bridge
L(836,339,836,244);L(836,368,726,368,726,244,836,244);                         // office
L(677,702,596,702,596,790,560,790,560,573,566,573);L(677,849,464,849,464,790,500,790,500,573,356,573,356,432,496,432); // lockers, decon, reactor
L(496,431,565,431);L(496,431,496,542);L(565,463,565,573,704,573,704,443,565,443);  // dark hall, lab
L(748,671,869,551,992,671,992,694,966,694,966,808);                            // under the bridge
L(903,322,903,517,1016,632,1060,632,1060,694,1196,694,1196,928,944,928,944,957,873,957,873,889); // right side
L(966,702,874,702,874,869);
L(903,294,903,244,1013,244,1013,368,903,368);                                  // admin
L(836,244,853,244,853,221,725,221,725,188);L(903,244,886,244,886,221,1013,221,1013,188);
{const p=[];for(let i=0;i<=12;i++){const a=Math.PI*(1-i/12);p.push(869+144*Math.cos(a),188-68*Math.sin(a));}L(...p);} // greenhouse dome
const F=[[147,617,300,722],[84,617,145,708],[303,617,347,708],[86,745,152,820],[42,805,77,843],[76,828,92,843],[134,828,152,844],[157,780,175,808],[296,715,346,752],[275,785,292,815],[297,787,329,820],[274,820,310,844],
[388,432,464,486],[406,486,446,509],[357,432,372,528],[499,428,520,452],
[640,465,704,489],[682,489,704,544],[590,517,656,544],
[597,702,608,788],[666,760,677,847],[632,718,657,728],
[751,804,848,826],[806,842,844,860],[749,870,779,917],[819,870,848,917],[765,692,844,706],[836,722,848,783],
[874,808,901,829],[935,808,966,829],[882,702,906,712],[902,702,961,710],[904,745,961,774],[934,725,958,745],[944,774,963,799],
[1023,742,1074,825],[1106,742,1157,825],[1136,694,1185,701],[1187,702,1197,728],[1186,745,1197,820],
[873,869,956,889],[1026,869,1057,889],[1128,869,1197,889],[876,889,908,916],[880,924,929,949],[1178,886,1197,926],
[729,244,757,254],[802,244,831,250],[738,292,767,305],[729,325,772,350],[822,300,834,327],
[929,280,991,342],[1003,244,1013,273],[950,244,1003,249],
[843,125,897,152],[782,128,823,137],[757,148,798,159],[765,174,805,181],[809,174,849,182],[887,173,928,180],[944,169,985,177],[767,200,810,207],[814,199,856,206],[882,199,925,206],[930,199,964,206],[967,199,1011,206],[921,136,964,146],[748,196,760,203]];
const V=[['launchpad',176,752],['reactor',368,543],['lab',689,456],['locker room',478,838],['medbay',799,905],['office',738,273],['admin',1000,356],['hallway',1044,650],['balcony',1041,912],['greenhouse',869,190],['storage',885,790],['comms',780,765]];
const T=6,C=[];
for(const w of W){const x1=X(w[0]),y1=Y(w[1]),x2=X(w[2]),y2=Y(w[3]);const l=Math.hypot(x2-x1,y2-y1),ux=(x2-x1)/l,uy=(y2-y1)/l;
 if(Math.abs(ux)<1e-6||Math.abs(uy)<1e-6)C.push([Math.min(x1,x2)-T/2,Math.min(y1,y2)-T/2,(Math.abs(x2-x1)+T)/64,(Math.abs(y2-y1)+T)/64,0]);
 else C.push([x1-ux*T/2+uy*T/2,y1-uy*T/2-ux*T/2,(l+T)/64,T/64,(Math.atan2(-uy,ux)*180/Math.PI+360)%360]);}
for(const f of F)C.push([X(f[0]),Y(f[1]),(f[2]-f[0])*S/64,(f[3]-f[1])*S/64,0]);
// is a point inside a collider
const inside=(c,x,y)=>{const a=c[4]*Math.PI/180,dx=x-c[0],dy=y-c[1];const u=dx*Math.cos(a)-dy*Math.sin(a),v=dx*Math.sin(a)+dy*Math.cos(a);return u>=0&&v>=0&&u<=c[2]*64&&v<=c[3]*64};
const hit=(x,y,m=0)=>{for(let i=-7-m;i<=7+m;i+=(14+2*m)/4)for(let j=1-m;j<=11+m;j+=(10+2*m)/3)for(const c of C)if(inside(c,x+i,y+j))return true;return false};
const st=[Math.round(X(1090)),Math.round(Y(845))];const G=2,seen=new Set([st+'']),q=[st];
while(q.length){const [x,y]=q.pop();for(const [a,b] of [[G,0],[-G,0],[0,G],[0,-G]]){const n=[x+a,y+b];if(seen.has(n+''))continue;if(n[0]<150||n[0]>1220||n[1]<0||n[1]>768){console.log('LEAK at',x,y,'image',(x-OX)/S|0,y/S|0);process.exit(1)}if(!hit(...n)){seen.add(n+'');q.push(n)}}}
const P=[...seen].map(k=>k.split(',').map(Number));const good=P.filter(p=>!hit(p[0],p[1],3)).sort((a,b)=>a[1]-b[1]||a[0]-b[0]);
let pick=[];for(let d=40;d>=15&&pick.length<166;d-=.5){pick=[];for(const p of good)if(pick.every(o=>Math.hypot(p[0]-o[0],p[1]-o[1])>=d))pick.push(p);}
const lost=V.filter(v=>!P.some(p=>Math.hypot(p[0]-X(v[1]),p[1]-Y(v[2]))<16)).map(v=>v[0]);
const n=x=>+x.toFixed(3),r=Math.round;
const lamps=[['launchpad',224,790,170,'#C8D2E6',0],['reactor',426,500,110,'#FFB464',3],['laboratory',620,500,115,'#D2F0FF',0],['decontamination',530,680,95,'#FFE68C',0],['locker room',590,800,115,'#FFF0DC',0],['communications',799,735,85,'#8CB4DC',1],['medbay',799,850,85,'#BEF0FF',0],['office',780,300,90,'#FFE6C8',0],['admin',960,310,90,'#96F0AA',0],['greenhouse',869,180,140,'#A0F0DC',0],['cafeteria',1085,780,165,'#FFF0D2',0],['storage',920,740,80,'#C8D28C',1],['balcony',1070,905,120,'#FFC896',0],['',570,895,120,'#FFD2C8',0],['',712,800,115,'#F0E6DC',0],['',712,655,80,'#DCE6FF',0],['',869,440,110,'#96BEFF',0],['',790,590,90,'#96BEFF',0],['',950,590,90,'#96BEFF',0],['',1035,655,80,'#FFF0D2',0],['',320,900,120,'#C8DCC8',0],['',530,500,85,'#C8AAA0',0],['',869,320,95,'#BED2E6',0]];
fs.writeFileSync('mira/mira_data.gml',`mp_mira_walls = [${C.map(c=>'['+c.map(n).join(', ')+']').join(', ')}];
mp_mira_amogus = [${pick.map(p=>`[${p}]`).join(', ')}];
mp_mira_vents = [${V.map(v=>`[${r(X(v[1]))}, ${r(Y(v[2]))}]`).join(', ')}];
mp_mira_names = [${V.map(v=>`"${v[0]}"`).join(', ')}];
mp_mira_start = [${st}];
mp_mira_rooms = [${lamps.filter(l=>l[0]).map(l=>`"${l[0]}"`).join(', ')}];
mp_mira_lamps = [${lamps.map(l=>`[${r(X(l[1]))}, ${r(Y(l[2]))}, ${r(l[3]*S)}, ${l[4]}, ${l[5]}]`).join(', ')}];
mp_mira_panels = [${[[426,470,24,'#FFC83C',2,0],[960,303,22,'#46E08C',1.4,1],[430,498,12,'#8CF0C8',2,1],[869,140,16,'#8CDCFF',1.2,1]].map(l=>`[${r(X(l[0]))}, ${r(Y(l[1]))}, ${l.slice(2).join(', ')}]`).join(', ')}];
`);
console.log('colliders',C.length,'amogus',pick.length,'reach',seen.size,'lost vents',lost.join());
// picture to check: red walls, green = reachable
const b64=fs.readFileSync('mira/user.png').toString('base64');
fs.writeFileSync('mira/check.html',`<body style="margin:0;background:#357"><svg width="1892" height="1536" viewBox="${OX} 0 946 768"><image href="data:image/png;base64,${b64}" x="${OX}" y="0" width="${1200*S}" height="768"/><g fill="#0f0" opacity=".35">${P.filter(p=>p[0]%4==0&&p[1]%4==0).map(p=>`<rect x="${p[0]-1}" y="${p[1]+5}" width="3" height="3"/>`).join('')}</g><g fill="red" opacity=".6">${C.map(c=>`<rect width="${c[2]*64}" height="${c[3]*64}" transform="translate(${c[0]} ${c[1]}) rotate(${-c[4]})"/>`).join('')}</g><g fill="#f0f">${pick.map(p=>`<circle cx="${p[0]}" cy="${p[1]}" r="2.5"/>`).join('')}</g><g fill="#0ff">${V.map(v=>`<circle cx="${X(v[1])}" cy="${Y(v[2])}" r="5"/>`).join('')}</g></svg>`);
