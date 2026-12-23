const fs=require('fs'),sharp=require('../Tools/Balance/node_modules/sharp'),d=require('../Tools/atlas.json')
let seed=112,r=()=>((seed=seed*16807%2147483647)/2147483647)
const xy=([x,y])=>[Math.round(535+x*.15),Math.round(900+y*.15)]
const gold='#dfba78',cream='#faebca',cyan='#8fe1eb',rust='#ff9a67',mint='#b6ddae',ink='#101f24'
let s='<svg xmlns="http://www.w3.org/2000/svg" width="1580" height="1310"><rect width="1580" height="1310" fill="#0c191f"/>'
function text(x,y,t,size=18,c=cream,a='start',font='Georgia',extra=''){s+='<text x="'+x+'" y="'+y+'" font-family="'+font+'" text-anchor="'+a+'" font-size="'+size+'" fill="'+c+'" '+extra+'>'+t+'</text>'}
function path(ps,c,w=1,fill='none',extra=''){s+='<polyline points="'+ps.join(' ')+'" stroke="'+c+'" fill="'+fill+'" stroke-width="'+w+'" stroke-linejoin="round" '+extra+'/>'}
function dot(x,y,n,c){s+='<circle cx="'+x+'" cy="'+y+'" r="'+n+'" fill="'+c+'"/>'}
s+='<defs><clipPath id="tile"><rect x="28" y="105" width="1150" height="1168"/></clipPath></defs><g clip-path="url(#tile)"><rect width="1190" height="1310" fill="#213b36"/>'
for(let i=0;i<750;i++){let x=r()*1170,y=r()*1300,h=6+r()*16;s+='<path transform="translate('+x+' '+y+') scale('+h/20+')" d="M0 -21L-6 -10H-3L-9 0H-2V4H2V0H9L3 -10H6Z" fill="#152f2c" stroke="#436053" stroke-width=".7"/>'}
for(let i=0;i<160;i++){let x=525+r()*190-95,y=1000+r()*150-75;path([[x,y],[x+12,y]],'#537963',2)}
path([...d.river,...d.far.slice().reverse()].map(xy),'#739593',2,'#20536a')
for(let p of [d.north,d.west]){let n=p===d.north;path([...p.map(xy),...(n?[[1500,-100],[-400,-100]]:[[-400,1700],[-400,-100]])],'#64747a',3,'#23343e')
for(let i=0;i<p.length;i+=6){let [x,y]=xy(p[i]),h=28+r()*48;if(!n)x-=22
s+='<g transform="translate('+x+' '+y+') scale('+h/60+')"><path d="M-42 0L0 -60 38 0Z" fill="#142531"/><path d="M-42 0L0 -60 -9 -29 -5 -23Z" fill="#62747d"/><path d="M-17 -36L0 -60 14 -38 1 -47 -6 -39 -5 -46Z" fill="#b4c5bf"/></g>'}}
for(let [p,c,w] of [[d.road,gold,5],[d.routes[0],cyan,4],[d.routes[1],rust,4],[d.bridge,cream,6]]){path(p.map(xy),ink,w+3);path(p.map(xy),c,w)}
for(let b of [0,6]){let c=b?mint:'#ffcf87',ps=[d.stops[b],d.stops[b?7:4]].map(xy);path(ps,c,2,'none','stroke-dasharray="4 4"');ps.forEach(([x,y],i)=>{dot(x,y,12,ink);dot(x,y,10,c);text(x,y+5,i+1,14,ink,'middle','Arial','font-weight="bold"')})}
for(let p of d.homes.slice(1)){let [x,y]=xy(p);path([[x-5,y+4],[x-5,y-3],[x,y-9],[x+5,y-3],[x+5,y+4],[x-5,y+4]],ink,1,gold)}
for(let p of [...d.camps,...d.posts]){let [x,y]=xy(p);path([[x-10,y+7],[x,y-10],[x+10,y+7],[x-10,y+7]],ink,2,'#df7964')}
function label(p,t,dx,dy,c=cream,marker=true){let [x,y]=xy(p);if(marker){dot(x,y,10,ink);path([[x-7,y],[x,y-7],[x+7,y],[x,y+7],[x-7,y]],c,2,ink)}if(Math.hypot(dx,dy)>34)path([[x+Math.sign(dx)*10,y],[x+dx-Math.sign(dx)*5,y+dy-6]],c,1)
let args=[x+dx,y+dy,t,20,c,dx<0?'end':'start','Georgia'];text(...args,'stroke="#122524" stroke-width="6" stroke-linejoin="round"');text(...args)}
label(d.posts[0],'West watch',18,6,'#f7b39a',false)
label(d.posts[1],'North watch',18,6,'#f7b39a',false)
label([-52,13],'Nordimer’s cottage',-20,7)
label(d.hut,'Morwen’s hut',-20,7)
label([1260,-73],'Ruined fort',26,-36,mint,false)
label([1890,310],'Horned Vault',18,-3,rust)
label([-617,-2730],'Frost Crypt',-20,8,cyan)
label([2370,-3470],'Webbed hollow',-22,7)
label([1820,-1780],'Candleville',-60,7,gold,false)
label(d.bridge[0],'Flute bridge',-20,44)
label([-2490,-4480],'Forgotten monastery',20,7)
label([-1350,-1790],'Giant’s Rest',-18,7)
label([-790,931],'Drowned shrine',-18,7)
label([900,1180],'Witch’s garden',18,7)
label(d.stops[4],'Ash Chapel',20,6,gold,false)

text(580,335,'N O R T H E R N   W O O D S',17,'#92af9a','middle')
text(286,868,'W E S T E R N   P I N E S',15,'#92af9a','middle')
text(540,1118,'M O R W E N ’ S   F E N',17,'#a7c8ad','middle')
text(1117,159,'N',24,gold,'middle');path([[1117,169],[1103,229],[1117,214],[1131,229],[1117,169]],gold,2,ink)
s+='</g><rect x="28" y="105" width="1150" height="1168" fill="none" stroke="#a78c5b"/>'
text(31,70,'N O R D I M E R',45,gold);text(1178,68,'Tillia   /   The starting valley',30,cream,'end')
function head(y,t){text(1210,y,t,24,gold);path([[1210,y+13],[1546,y+13]],'#645b44')}
head(138,'Routes &amp; landmarks')
;['Village road','Frost Crypt path','Horned Vault path','Tar camp','Landmark'].forEach((t,i)=>{let y=192+i*38,c=[gold,cyan,rust,'#df7964',cream][i];if(i<3)path([[1210,y-6],[1240,y-6]],c,4);else if(i===3)path([[1216,y],[1225,y-16],[1234,y]],c,2,c);else path([[1216,y-6],[1225,y-15],[1234,y-6],[1225,y+3],[1216,y-6]],cream,2);text(1255,y,t,18,cream,'start','Arial')})
for(let b of [0,1]){let y=418+b*305;head(y,b?'The forgotten rod':'The stolen bell');let titles=b?['Venn’s camp','Ruined fort']:['Enid’s camp','Ash Chapel'];titles.forEach((t,i)=>{let v=y+50+43*i;dot(1225,v-6,11,b?mint:'#ffcf87');text(1225,v-1,i+1,14,ink,'middle','Arial');text(1255,v,t,18,cream,'start','Arial')});let hints=b?['Fight the Tar inside the fort.','Take the cane rod back to Venn.','Reward • Foil']:['Defeat the chapel watchmen.','Bring the bell home to Enid.','Reward • Crown'];hints.forEach((t,i)=>text(1210,y+148+i*30,t,17,cream,'start','Arial'))}
head(1030,'Beyond the river')
;['Defeat Veyra in the hollow.','Play the flute at the bridge','to reach the sealed checkpoint.'].forEach((t,i)=>text(1210,1080+i*27,t,17,cream,'start','Arial'))
path([[1210,1195],[1360,1195]],gold,3);text(1210,1225,'1,000 world pixels',16,gold,'start','Arial')
text(1210,1260,'Terrain symbols are illustrative.',15,'#a6b7b1','start','Arial')
s+='</svg>'
fs.writeFileSync('Images/World/Tillia.svg',s)
sharp(Buffer.from(s)).png().toFile('Images/World/Tillia.png')
sharp(Buffer.from(s)).resize(790).png().toFile('Tools/atlas-preview.png')
