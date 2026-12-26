// Three standalone Mod Portal gallery panels. Uses the same Sharp setup as build.cjs.
const fs = require("node:fs");
const path = require("node:path");
const sharp = require("sharp");
const root = path.resolve(__dirname, "../..");
const out = path.join(__dirname, "gallery");
const blue="#6bd5ff", gold="#ffbd5d", mint="#52efd1", violet="#bc9aff";
const white="#f6f9ff", grey="#b8c9e0", ink="#091224", line="#2e405f";
const xml=s=>String(s).replaceAll("&","&amp;").replaceAll("<","&lt;");
const t=(x,y,s,size=32,c=white,w=600,a="start",ls=0)=>'<text x="'+x+'" y="'+y+'" font-family="Segoe UI, sans-serif" font-size="'+size+'" font-weight="'+w+'" text-anchor="'+a+'" letter-spacing="'+ls+'" fill="'+c+'">'+xml(s)+'</text>';
const cap=(x,y,s,c=mint,size=22)=>t(x,y,s,size,c,700,"start",2.6);
const box=(x,y,w,h,fill,stroke="none",r=0)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="2"/>';
const ring=(x,y,r,f,s="none",w=2)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+f+'" stroke="'+s+'" stroke-width="'+w+'"/>';
const p=(d,f="none",s="none",w=3)=>'<path d="'+d+'" fill="'+f+'" stroke="'+s+'" stroke-width="'+w+'" stroke-linejoin="round" stroke-linecap="round"/>';
const place=(x,y,contents)=>'<g transform="translate('+x+' '+y+')">'+contents+'</g>';
const many=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join("");
function art(file,x,y,size) {
  const data=fs.readFileSync(path.join(root,"graphics",file+".png")).toString("base64");
  return '<image x="'+(x-size/2)+'" y="'+(y-size/2)+'" width="'+size+'" height="'+size+'" xlink:href="data:image/png;base64,'+data+'"/>';
}
const machine=(file,x,y,z)=>art('machines/'+file,x,y,z)+art('machines/'+file+'-idle',x,y,z);
function page(body,accent) {
  return Buffer.from('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1600" height="900"><defs>'+
    '<linearGradient id="night" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#12223e"/><stop offset="1" stop-color="#070e1e"/></linearGradient>'+
    '<radialGradient id="halo"><stop stop-color="'+accent+'" stop-opacity=".32"/><stop offset="1" stop-color="'+accent+'" stop-opacity="0"/></radialGradient>'+
    '<pattern id="grid" width="44" height="44" patternUnits="userSpaceOnUse"><circle cx="12" cy="12" r="1.4" fill="#3c5274" opacity=".68"/></pattern></defs>'+
    box(0,0,1600,900,"url(#night)")+box(0,0,1600,900,"url(#grid)")+ring(1270,215,618,"url(#halo)")+
    box(0,0,1600,8,accent)+body+"</svg>");
}
function mast(n,color) {
  return cap(80,77,"RAZI EXPANSION",white,24)+cap(340,77,"/   RESONANCE",color,24)+
    many(6,i=>p('M'+(1290+i*17)+' 60h9l-9 17h-9z',color))+cap(1415,77,"0"+n+" / 03",white,22)+box(80,110,1440,2,line);
}
function cover(uk) {
  const s=(en,ua)=>uk?ua:en;
  let g=cap(82,116,s("A RAZI PROTOCOL EXPANSION","РОЗШИРЕННЯ ДЛЯ RAZI PROTOCOL"),mint,26);
  g+=t(76,262,"RAZI EXPANSION",68,white,700,"start",1);
  g+=t(72,396,"RESONANCE",124,gold,800,"start",-3);
  g+=t(82,490,s("Bring Exotic Space Industries into","Інтегруйте Exotic Space Industries"),41,white,500);
  g+=t(82,550,s("your factory, from steel to space.","у свою фабрику. Від сталі до космосу."),41,white,500);
  const cx=1213,cy=346;
  for(const r of [199,242,289,320])g+=ring(cx,cy,r,"none",r===242?"#4b8990":"#315172",r===242?3:1.6);
  g+=many(72,i=>'<g transform="rotate('+(5*i)+' '+cx+' '+cy+')">'+box(cx-1,cy-306,2,i%3?8:16,i%3?"#508294":mint)+'</g>');
  g+=ring(cx,cy,239,"url(#halo)")+machine("rxr-matrix-bench",cx,cy+6,413)+ring(cx,cy,52,"url(#halo)");
  for(const [id,x,y,c] of [["w",1042,175,blue],["g",1384,175,mint],["q",1384,517,violet],["h",1042,517,gold]]){
    g+=ring(x,y,62,ink,c,3)+art("icons/pack-"+id,x,y,78);
  }
  const tags=[
    ["NAUVIS","НАУВІС","Make steel and circuits","Сталь та електроніка",blue],
    ["GAIA","ГЕЯ","Record reference matrices","Еталонні матриці",mint],
    ["ORBIT","ОРБІТА","Complete certification","Сертифікація",gold]
  ];
  g+=box(0,705,1600,195,"#0b172b");
  tags.forEach(([en,ua,v,w,c],i)=>{
    const x=85+500*i;
    g+=box(x,701,430,5,c)+cap(x,767,s(en,ua),c,23)+t(x,829,s(v,w),32,white,650);
    if(i<2)g+=p('M'+(x+444)+' 782h27l-11 -11m11 11l-11 11',"none","#7e95b8",4);
  });
  return page(g,mint);
}
function symbol(i,c){
  if(i===0)return p("M0 -48C-14 -23 -38 0 -38 16A38 38 0 1 0 38 16C38 0 14 -23 0 -48Z","#236b9d",c,4)+p("M-20 14Q-18 32 0 34","none",white,6);
  if(i===1)return p("M-48 -17L-32 44H32L48 -17Z","#6d432f",c,4)+
    p("M-40 -17H43L31 6H-32Z",c)+p("M-20 -30L-12 -45M5 -30L13 -45","none",c,5)+p("M-24 21H24","none",white,4);
  if(i===2)return many(3,j=>place(0,j*19-16,p("M-52 0L12 -27L52 -6L-11 21Z",j===2?"#4579b2":"#213958",c,4)+p("M-52 0V10L-11 31L52 4V-6L-11 21Z","#213958",c,3)));
  return p("M0 -55L40 -16L19 43L-12 52L-42 -9Z","#15605f",c,4)+p("M0 -55L4 -1L-12 52L-30 -8Z",c)+p("M-42 -9L4 -1L40 -16M4 -1L19 43","none",white,3);
}
function shared(uk){
  const s=(en,ua)=>uk?ua:en;
  let g=mast(2,blue)+t(78,218,s("Reuse your 248k machines","Використовуйте наявні машини 248k"),uk?67:76,white,750);
  g+=t(82,287,s("43 recipes from Exotic Space Industries now run on four familiar machines.","43 рецепти Exotic Space Industries тепер працюють на чотирьох знайомих машинах."),uk?32:35,grey,500);
  const rows=[
    ["Purifier","Очисник","Washing","Промивання",14,blue],
    ["Arc furnace","Дугова піч","Melting","Плавка",16,gold],
    ["Caster","Ливарня металів","Casting","Лиття",7,violet],
    ["Grower","Вирощувач кристалів","Crystal growth","Ріст кристалів",6,mint]
  ];
  rows.forEach(([a,b,action,doing,count,c],i)=>{
    const x=80+i*366;
    g+=box(x,354,342,375,"#14253e","#324868",25)+ring(x+171,454,74,ink)+place(x+171,452,symbol(i,c));
    g+=t(x+171,585,s(a,b),uk?27:37,white,700,"middle")+t(x+171,642,count,50,c,750,"middle")+t(x+171,689,s(action,doing),26,grey,500,"middle");
  });
  g+=box(80,802,12,44,mint)+t(116,835,s("Select the recipe before connecting pipes to the new line.","Спочатку виберіть рецепт, потім під’єднуйте труби."),32,white,600);
  return page(g,blue);
}
function packaging(uk){
  const s=(en,ua)=>uk?ua:en;
  let g=mast(3,gold)+t(78,217,s("A batch of 30 superconductors","Партія з 30 надпровідників"),72,white,750);
  g+=t(82,279,s("Trade a test report and two carbon nanotubes for lower material use.","Протокол випробувань і дві вуглецеві нанотрубки дають змогу заощадити сировину."),uk?31:34,grey,500);
  g+=ring(304,500,202,"url(#halo)")+ring(304,500,184,"none","#8b704f",2);
  g+=machine("rxr-packager",304,500,393);
  g+=t(304,744,s("Packaging station","Станція корпусування"),uk?32:35,gold,700,"middle");
  g+=box(580,337,938,422,"#12233c","#394e6b",24);
  g+=cap(620,396,s("INPUT","РЕСУРС"),grey,21)+t(1086,395,s("EM plant","ЕМ-установка"),26,blue,700,"middle")+t(1365,395,s("Station","Станція"),26,gold,700,"middle");
  const rows=[["Holmium plates","Гольмієві пластини"],["Copper plates","Мідні пластини"],["Tin plates","Олов’яні пластини"],["Plastic bars","Пластмаса"],["Light oil","Дизельне пальне"]];
  rows.forEach(([a,b],i)=>{
    const y=462+65*i;
    g+=box(617,y-44,862,1.5,line)+t(620,y,s(a,b),29,white,500)+t(1086,y,i===4?50:10,32,blue,750,"middle")+
       p("M1180 "+(y-10)+"h72l-10 -9m10 9l-10 9","none","#6883a4",3)+t(1365,y,i===4?40:8,32,gold,750,"middle");
  });
  g+=t(80,838,s("The electromagnetic plant includes its 50% productivity bonus. No modules.","Бонус продуктивності електромагнітної установки +50% враховано. Без модулів."),29,grey,500);
  return page(g,gold);
}
async function main(){
  for(const lang of ["en","uk"]){
    const dir=path.join(out,lang);
    fs.mkdirSync(dir,{recursive:true});
    for(const [name,draw] of [["01-resonance",cover],["02-machines",shared],["03-superconductors",packaging]]){
      await sharp(draw(lang==="uk")).png().toFile(path.join(dir,name+".png"));
    }
  }
}
main().catch(e=>{console.error(e);process.exitCode=1});
