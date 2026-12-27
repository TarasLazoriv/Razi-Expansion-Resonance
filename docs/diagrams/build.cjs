// Original vector artwork for Razi Expansion - Resonance. Run with Node + sharp.
// No extracted game sprites, linked fonts or remote resources.
const fs = require("node:fs");
const path = require("node:path");
const sharp = require("sharp");
const {version} = require("../../info.json");
const W=1200, ink="#081126",paper="#f3f9ff",muted="#b8cae2";
const sky="#65d9ff", mint="#46f2c5", sun="#ffca54", orange="#ff8750", berry="#ff719e", iris="#ba98ff", blue="#80a7ff";
const tones={sky:[sky,"#2880e7"],mint:[mint,"#13a5ac"],sun:[sun,"#f57123"],orange:[orange,"#d03b45"],berry:[berry,"#dd3e80"],iris:[iris,"#7c56f1"],blue:[blue,"#3751dc"]};
const gradient=(name,c1,c2,vertical=false)=>'<linearGradient id="'+name+'" x1="0" y1="0" x2="'+(vertical?0:1)+'" y2="1"><stop stop-color="'+c1+'"/><stop offset="1" stop-color="'+c2+'"/></linearGradient>';
const radial=(name,c)=>'<radialGradient id="'+name+'"><stop stop-color="'+c+'" stop-opacity=".35"/><stop offset="1" stop-color="'+c+'" stop-opacity="0"/></radialGradient>';
const url=k=>'url(#'+k+')';
const fill=k=>tones[k]||['metal','iron','coal','fire'].includes(k)?url(k):k;
const escape=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;');
const g=(x,y,z,body,a="")=>'<g transform="translate('+x+' '+y+') scale('+z+')" '+a+'>'+body+'</g>';
const rect=(x,y,w,h,c,r=0,a=1,stroke="none",sw=1)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+fill(c)+'" opacity="'+a+'" stroke="'+stroke+'" stroke-width="'+sw+'"/>';
const circle=(x,y,r,c,a=1,stroke="none",sw=1)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+fill(c)+'" opacity="'+a+'" stroke="'+stroke+'" stroke-width="'+sw+'"/>';
const p=(d,c,stroke="none",sw=1,a=1)=>'<path d="'+d+'" fill="'+fill(c)+'" stroke="'+stroke+'" stroke-width="'+sw+'" opacity="'+a+'" stroke-linejoin="round" stroke-linecap="round"/>';
const line=(d,c,w=3,a=1)=>p(d,'none',c,w,a);
const txt=(x,y,s,size,c=paper,align="middle",weight=700,spacing=0,font="Segoe UI, Arial, sans-serif")=>'<text x="'+x+'" y="'+y+'" fill="'+c+'" text-anchor="'+align+'" font-family="'+font+'" font-weight="'+weight+'" letter-spacing="'+spacing+'" font-size="'+size+'">'+escape(s)+'</text>';
const mono=(x,y,s,size,c=paper,align="middle")=>txt(x,y,s,size,c,align,700,1,'Consolas, DejaVu Sans Mono, monospace');
const glyph=(x,y,z,c)=>g(x,y,z,p("M0 -11 Q1 -1 10 0 Q1 2 0 11 Q-1 1 -10 0 Q-1 -1 0 -11",c));
const ticks=(x,y,n,c)=>g(x,y,1,Array.from({length:n},(_,i)=>p("M"+(i*14)+" 0h7l-7 12h-7z",c)).join(''));
const arrow=(d,x,y,c,down=false)=>line(d,ink,11)+line(d,c,5)+g(x,y,1,p(down?'M-11 -15 L0 3 L11 -15Z':'M-15 -11 L3 0 L-15 11Z',c));
const right=(x1,y,x2,c)=>arrow('M'+x1+' '+y+' H'+(x2-6),x2,y,c);
const up=(d,x,y,c)=>line(d,ink,11)+line(d,c,5)+g(x,y,1,p("M-11 15 L0 -3 L11 15Z",c));
const down=(x,y1,y2,c)=>arrow('M'+x+' '+y1+' V'+(y2-5),x,y2,c,true);
const defs='<defs>'+gradient('space','#111d37','#070d1d')+gradient('metal','#dce9ff','#6686bb')+
 gradient('iron','#b9e6ff','#4672c2')+gradient('coal','#7783a2','#243354')+gradient('panel','#1d3150','#0f1e39')+
 gradient('fire','#fff5a4','#ff5816',true)+Object.entries(tones).map(([k,v])=>gradient(k,...v)+radial(k+'-glow',v[0])).join('')+
 '<pattern id="grid" width="32" height="32" patternUnits="userSpaceOnUse"><circle cx="3" cy="3" r="1.3" fill="#92c3fd" opacity=".2"/></pattern>'+
 '<pattern id="hatch" width="14" height="14" patternUnits="userSpaceOnUse"><path d="M-2 2L2 -2M0 14L14 0M12 16L16 12" stroke="#ffffff" opacity=".16" stroke-width="3"/></pattern></defs>';
// Icons are drawn on a 100-unit grid around the origin.
function rock(x,y,z,k="iron"){
 return g(x,y,z,
  p('M-43 11L-27 -25L3 -40L32 -21L45 9L19 35L-19 33Z',k,ink,4)+
  p('M-41 10L-26 -24L-13 -10L-17 10Z','#fff','none',0,.32)+
  p('M-25 -24L3 -38L31 -20L10 -15L-13 -10Z','#fff','none',0,.56)+
  p('M-17 10L-13 -10L10 -15L25 8L0 22Z','#fff','none',0,.1)+
  p('M-41 11L-17 10L0 22L-17 31Z M10 -15L31 -20L25 8Z',ink,'none',0,.28)+
  p('M0 22L25 8L43 9L18 33L-17 31Z',ink,'none',0,.49)+
  line('M-26 -24L3 -38L13 -32M-17 10L-13 -10L10 -15','#fff',2,.75));
}
function ore(k='iron'){
 return rock(-17,-6,.78,k)+rock(14,6,.89,k)+rock(-24,24,.49,k)+rock(35,-30,.21,k)+glyph(8,-38,.65,paper);
}
function powder(k){
 return [[2,-19,.47],[-16,-9,.47],[17,-4,.46],[-29,13,.38],[-7,10,.43],[9,17,.49],[32,16,.32],[-19,28,.27],[34,-22,.19],[-36,-31,.17],[-41,-8,.11],[1,37,.09]].map(a=>rock(...a,k)).join("");
}
function crystal(x,y,s,k,angle=0){
 return g(x,y,s,'<g transform="rotate('+angle+')">'+p('M-20 -21L0 -47L19 -23L19 28L0 42L-20 27Z',k,ink,4)+p('M-18 -21L0 -44L17 -22L1 -10Z','#fff','none',0,.56)+p('M1 -10L17 -22L17 27L1 39Z','#132141','none',0,.4)+line('M0 38L1 -10L-17 -21M-14 -18V19','#fff',2,.7)+'</g>');
}
const enriched=()=>crystal(-23,5,.75,'mint',-25)+crystal(24,10,.73,'mint',30)+crystal(0,-2,1,'mint',5)+glyph(28,-32,.95,paper)+glyph(-30,-37,.55,mint);
const drop=(k='sky')=>p("M0 -47C-8 -20 -33 -6 -33 14A33 33 0 0 0 33 14C33 -6 8 -20 0 -47Z",k,ink,4)+line('M-20 18Q-24 6 -8 -9','#fff',6,.68)+line('M22 11Q21 30 4 34',ink,5,.29);
function plates(k="metal"){
 return [-1,0,1].map((n)=>g(0,-n*15,1,p('M-44 0L12 -24L45 -8L45 4L-11 27L-44 11Z',k,ink,4)+p('M-43 0L12 -23L43 -8L-11 14Z','#fff','none',1,.42)+p('M-42 2L-11 16L-11 25L-42 10Z',ink,'none',1,.4)+line('M-39 0L-10 13L42 -8','#fff',2,.77)+p('M-22 -6L-7 -13L23 1L8 7Z','#fff','none',0,.35))).join("");
}
function crucible(){
 return p('M-38 -24H38L29 26L17 37H-19L-29 25Z','coal',ink,4)+
  p('M-32 -17L-20 25L-6 32L-14 -20Z','#abbae4','none',0,.35)+
  p('M-42 -26L-19 -38H26L50 -23L26 -10H-19Z','fire',ink,4)+
  line('M-41 -25L-20 -14H25L48 -23','#ffe594',4)+p('M29 -15Q39 -20 47 -25L46 22Q42 30 37 22L36 -3Q25 8 23 -4L23 -13Z','fire')+
  line('M-23 9L-18 23L-9 26H17L21 21',orange,4)+glyph(5,-21,.75,'white')+glyph(-23,-47,.6,sun);
}
function furnace(){
 return rect(-35,-29,70,62,"coal",7,1,ink,4)+rect(-29,-18,58,42,ink,5)+
  rect(-22,-9,44,31,"orange",5)+line('M-34 -21H34M-30 30H30',muted,4)+
  [-25,0,25].map(x=>rect(x-5,-43,10,19,'metal',2,1,ink,2)).join('')+
  p('M-15 22Q-19 8 -6 0L-5 9L4 -8Q22 11 14 22Z','fire')+
  rect(-42,32,84,11,'coal',3,1,ink,3)+ticks(-18,32,4,sun);
}
function crusher(){
 return p("M-45 -32H45L29 5V35H-29V5Z","metal",ink,4)+rect(-48,-38,96,11,'sun',2,1,ink,4)+
 rect(-36,-17,72,34,ink,10)+[-16,16].map(x=>circle(x,0,14,'coal')+circle(x,0,7,'metal')+circle(x,0,3,ink)).join('')+
 rect(-36,23,72,14,'sun',1,1,ink,3)+ticks(-22,24,4,ink)+rect(-25,37,50,8,'coal',2);
}
function flask(){
 return p('M-14 -40H14V-11L39 28Q44 40 30 40H-30Q-44 40 -39 28L-14 -11Z','#273e66',sky,4)+
 p('M-30 30L-15 4Q-7 12 14 3L30 30Z','mint',mint,4)+rect(-21,-45,42,9,sky,3)+
 circle(2,-13,5,mint)+circle(-18,21,4,paper)+circle(-4,-30,3,paper)+circle(14,24,5,paper,.7);
}
function wafer(){
 return g(0,0,1,'<g transform="rotate(45)">'+rect(-32,-32,64,64,'iris',6,1,ink,3)+rect(-24,-24,48,48,ink,3)+[-14,0,14].map(x=>[-14,0,14].map(y=>rect(x-6,y-6,12,12,'mint',2)).join('')).join('')+'</g>')+glyph(32,-24,.96,paper);
}
function badge(x,y,k,art,z=1){
 return g(x,y,z,circle(0,0,106,url(k+'-glow'))+circle(0,0,58,'#0b1b34',1,tones[k][0],2)+circle(0,0,51,tones[k][0],.08)+art);
}
function emblem(k){
 return circle(0,0,19,k)+line('M-16 10Q-45 17 -5 0T17 -7',ink,8)+line('M-16 10Q-45 17 -5 0T17 -7',paper,3)+glyph(19,-19,.48,paper);
}
const charts = {integration, ore:oreFlow, yield:yields, steel, research:science, matrix};
function page(slug,k,h,title,sub){
 const keys=Object.keys(charts);
 const number=n=>String(n).padStart(2,"0");
 const index=keys.indexOf(slug);
 if(index<0) throw Error("Unregistered diagram "+slug);
 const c=tones[k][0];
 let s='<svg xmlns="http://www.w3.org/2000/svg" width="'+W+'" height="'+h+'" viewBox="0 0 '+W+' '+h+'" role="img"><title>'+escape(title)+'</title><desc>'+escape(sub)+'</desc>'+defs;
 s+=rect(0,0,W,h,url("space"))+rect(0,0,W,h,url('grid'))+circle(1130,15,420,url(k+'-glow'),.8)+circle(0,h,430,url('blue-glow'),.35)+rect(0,0,W,6,k);
 s+=g(76,58,1.1,emblem(k))+txt(120,67,'RAZI EXPANSION',24,paper,'start',800,2.3)+txt(371,67,'/',25,muted)+txt(398,67,'RESONANCE',24,c,'start',800,2.3)+mono(604,67,version,22,muted,'start');
 s+=ticks(926,51,6,c)+mono(1146,67,number(index+1)+' / '+number(keys.length),23,paper,'end');
 s+=txt(50,144,title,57,paper,"start",800,-.9)+txt(53,188,sub,28,muted,'start',500);
 return s;
}
function footer(h,k,s){
 return line('M52 '+(h-80)+'H1148','#2b415f',2)+circle(73,h-41,16,tones[k][0],.18)+txt(73,h-33,'i',24,tones[k][0])+txt(107,h-32,s,24,muted,'start',500)+'</svg>';
}

// The top branches follow tech-links.merged. The lower rows count the
// 70 transferred jobs checked on the destination machines in tests/control.lua.
function integration(uk){
 const tr=(en,ua)=>uk?ua:en;
 const h=1244;
 let s=page('integration','mint',h,tr('One tech tree, shared machines','Спільні технології та машини'),
   tr('How Exotic Space Industries fits into Razi Protocol','Як Exotic Space Industries працює у складі Razi Protocol'));
 function heading(y,label,summary){
   return rect(50,y-23,7,25,mint,2)+txt(72,y,label,27,mint,'start',800,1.4)+
     txt(1148,y,summary,26,paper,'end',600)+line('M50 '+(y+17)+'H1150','#304968',2);
 }
 function label(x,y,value,size,color=paper,align='middle',weight=700){
   const rows=Array.isArray(value)?value:[value];
   return rows.map((v,i)=>txt(x,y+size*(.34+1.12*(i-(rows.length-1)/2)),v,size,color,align,weight)).join('');
 }
 function gear(x,y,r,k){
   const teeth=Array.from({length:8},(_,i)=>'<g transform="rotate('+(i*45)+')">'+rect(-4,-25,8,13,k,1)+'</g>').join('');
   return g(x,y,r/25,teeth+circle(0,0,19,k)+circle(0,0,9,ink)+circle(0,0,4,'metal'));
 }
 const plinth=rect(-44,30,88,13,'coal',3,1,ink,3)+rect(-36,33,72,4,'metal',1);
 const puff=line('M-6 -1C-17 -15 5 -14 -4 -28',paper,5,.8)+line('M6 -1C-5 -10 16 -12 7 -21',paper,4,.55);
 function assembler(steam){
   const accent=steam?'sky':'sun';
   return plinth+rect(-37,-25,74,58,'metal',5,1,ink,4)+rect(-32,-14,64,41,ink,4)+
     rect(-42,-26,84,10,accent,2,1,ink,3)+rect(-28,-39,14,14,'coal',2,1,ink,3)+
     gear(12,6,17,accent)+gear(-12,-1,11,'metal')+
     (steam?g(-18,-40,.78,puff):p('M-26 23Q-33 15 -21 5L-20 13L-13 6Q-2 15 -10 23Z','fire'));
 }
 const arm=plinth+rect(-23,14,46,17,'metal',4,1,ink,3)+
   line('M0 19L-27 -13L12 -37L38 -15',ink,19)+line('M0 19L-27 -13L12 -37L38 -15',sky,11)+
   [-27,12,0].map((x,i)=>g(x,[-13,-37,19][i],1,circle(0,0,10,'metal',1,ink,3)+circle(0,0,4,ink))).join('')+
   line('M32 6L29 -10L44 -20L54 -9',paper,5)+g(-35,-29,.64,puff);
 const lab=plinth+p('M-42 20V7A42 42 0 0 1 42 7V20Z','iris',ink,4)+
   line('M-42 16L-25 -24L0 -34L25 -24L42 16ZM-25 -24L0 16L25 -24M-36 -11H36',paper,2.5,.74)+
   rect(-45,16,90,14,'metal',2,1,ink,3)+rect(-12,12,24,18,'coal',2,1,ink,3)+circle(0,20,4,mint);
 const simulation=rect(-43,-33,86,62,'metal',6,1,ink,4)+rect(-35,-25,70,44,ink,4)+
   line('M-29 0H-19L-11 -13L0 9L8 -2L13 2H29',iris,4)+rect(-9,29,18,9,'coal')+
   rect(-28,36,56,7,'metal',2)+circle(30,24,2.4,mint);
 const refinery=plinth+[-25,0,25].map((x,i)=>{
   const y=i===1?-45:-27;
   return rect(x-11,y,22,30-y,'metal',9,1,ink,3)+rect(x-11,y+13,22,8,'mint',1,1,ink,2)+
     rect(x-11,14,22,7,'coal',1,1,ink,2);
 }).join('')+line('M-36 6H-17V-5H16V6H36',ink,8)+line('M-36 6H-17V-5H16V6H36',mint,4);

 s+=heading(250,tr('RESEARCH','ДОСЛІДЖЕННЯ'),
    tr('Four research steps folded into three existing technologies','Чотири дослідження об’єднано з трьома наявними'));
 const branches=[
   [184,'sun',assembler(false),tr(['Burner','assembler'],['Паливний','складальний автомат'])],
   [463,'sky',assembler(true),tr(['Steam','assembler'],['Паровий','складальний автомат'])],
   [737,'sky',arm,tr(['Reinforced','steam inserters'],['Маніпулятори','парової епохи'])],
   [1016,'iris',lab,tr(['High-throughput','laboratory'],['Велика','лабораторія'])]
 ];
 for(const [x,k,icon,name] of branches){
   s+=badge(x,336,k,icon,.84)+label(x,427,name,uk?23:26);
 }
 s+=down(184,465,503,sun)+down(1016,465,503,iris)+
   line('M463 465V470Q463 482 475 482H725Q737 482 737 470V465',sky,5)+
   g(600,501,1,p('M-11 -15 L0 3 L11 -15Z',sky))+line('M600 482V493',sky,5);
 for(const [x,w,c,title] of [[184,270,sun,tr('Dark age','Темна доба')],
   [600,488,sky,tr('Steam-powered mining','Видобуток за допомогою пари')],
   [1016,270,iris,tr('Computer core','Комп’ютерне ядро')]]){
   s+=rect(x-w/2,511,w,64,ink,13,1,c,2)+rect(x-w/2,511,w,64,c,13,.12)+label(x,542,title,uk?26:29,c);
 }
 const jobs=[
   ['orange',furnace(),3,tr('Coke furnace','Коксова піч'),tr('Standard furnaces','Звичайні печі')],
   ['sun',crusher(),18,tr(['Ore crusher and','high-speed ore crusher'],['Дробарка руди й дробарка','з вольфрамовими щоками']),tr('Electric or big crusher','Електрична або велика дробарка')],
   ['sky',crucible(),43,tr(['Purifier, arc furnace,','caster and grower'],['Очисник, дугова піч,','ливарня й вирощувач']),
     tr(['248k purifier, arc furnace,','caster and crystal grower'],['Очисник, дугова піч, ливарня','й вирощувач кристалів 248k'])],
   ['mint',refinery,5,tr(['Ceramic and coke plant','and advanced refinery'],['Герметичний хімзавод і','покращений НПЗ']),
     tr('Chemical plant and oil refinery',['Хімічний і нафтопереробний','заводи'])],
   ['iris',simulation,1,tr('Data center','Центр обробки даних'),tr('Small simulation chamber','Мала камера моделювання')]
 ];
 const total=jobs.reduce((sum,row)=>sum+row[2],0);
 s+=heading(642,tr('PRODUCTION','ВИРОБНИЦТВО'),
   tr(total+' recipes moved to existing machines',total+' рецептів перенесено на наявні машини'));
 s+=txt(67,704,'EXOTIC INDUSTRIES',21,muted,'start',700,1.7)+
    txt(577,704,tr('USE IN RESONANCE','У RESONANCE'),21,muted,'start',700,1.7)+
    txt(1077,704,tr('RECIPES','РЕЦЕПТІВ'),21,muted,'middle',700,1.2);
 jobs.forEach(([k,art,n,from,to],i)=>{
   const c=tones[k][0],y=756+87*i;
   s+=rect(50,y-38,1100,78,url('panel'),11,.88)+rect(50,y-34,5,70,c,2)+
     label(71,y,from,uk?24:26,paper,'start',600)+right(431,y,477,c)+badge(532,y,k,art,.56)+
     label(580,y,to,uk?25:27,paper,'start')+line('M1009 '+(y-23)+'v46','#3b5475',2)+
     mono(1078,y+14,n,40,c);
 });
 return s+footer(h,'mint',tr('Machines already on your map keep their recipes and inventories.',
   'Уже встановлені машини зберігають свої рецепти й вміст.'));
}

function oreFlow(uk){
 const tr=(en,ua)=>uk?ua:en;
 const h=1092;
 let s=page('ore',"mint",h,tr('Iron and copper','Залізо й мідь'),tr('One line per metal. Start with 100 ore and choose your caster.','Окрема лінія для кожного металу. Візьміть 100 одиниць руди й оберіть ливарню.'));
 function stage(x,y,k,art,count,label){
   return badge(x,y,k,art,.94)+txt(x,y+102,count,43,tones[k][0])+txt(x,y+138,label,27);
 }
 s+=stage(180,292,'blue',ore(),100,tr('Raw ore','Руда'))+
    stage(600,292,'sky',powder('iron'),150,tr('Crushed ore','Подрібнена руда'))+
    stage(1020,292,'mint',enriched(),100,tr('Enriched ore','Збагачена руда'));
 function step(x,y,w,label,number,c){
   return right(x-w/2,y,x+w/2,c)+txt(x,y-22,label,24,c)+txt(x,y+40,number,23,paper);
 }
 s+=step(390,292,248,tr('Crush','Подрібнення'),tr('1 → 1.5','1 → 1,5'),sky)+
    step(810,292,248,tr('Enrich','Збагачення'),'9 → 6',mint);
 s+=arrow('M1020 455 V462 Q1020 484 998 484 H208 Q180 484 180 513 V524',180,530,mint,true)+
    rect(241,460,590,48,'#103441',24,1,'#23776e',2)+txt(536,492,tr('Purifier · 10 ore + 50 water → 10 purified','Очисник · 10 руди + 50 води → 10 очищеної'),24,mint);
 s+=stage(180,615,'mint',ore('mint'),100,tr('Purified ore','Очищена руда'))+
     step(390,615,248,tr('Arc furnace','Дугова піч'),'1 → 20',sun)+
     stage(600,615,'sun',crucible(),uk?'2 000':'2,000',tr('Molten metal','Розплав'));
 s+=arrow("M680 615 H764 V594 Q764 576 782 576 H817",824,576,sky)+
    arrow("M764 615 V745 Q764 763 782 763 H817",824,763,sun)+circle(764,615,8,paper);
 function out(y,k,value,title,note){
   const c=tones[k][0];
   return rect(844,y-70,307,126,url("panel"),18,1,c,2)+g(894,y-24,.70,plates(k))+txt(980,y-5,value,48,c,'start')+txt(997,y+31,title,24,paper)+txt(997,y+89,note,22,c);
 }
 s+=out(576,"sky","200",tr("248k caster","Ливарня 248k"),tr("10 melt → 1 plate","10 од. → 1 плита"))+
    out(763,"sun","300",tr("Space Age foundry","Ливарня Space Age"),tr("20 melt → 3 plates (+50%)","20 од. → 3 плити (+50%)"));
 s+=rect(50,900,1100,91,'#142c47',18)+g(108,944,.60,drop())+txt(166,938,tr("Filter the wastewater","Фільтруйте стоки"),27,sky,"start")+
    txt(166,972,tr("Enrichment and washing share one drain. Route acidic waste separately.","Стоки збагачення й промивання об’єднайте. Кислотні ведіть окремо."),24,paper,"start",500);
 return s+footer(h,"mint",tr("Long-run averages with standard casting, no modules and no ore recovery.","Середній вихід у тривалій роботі. Без модулів і повторної обробки руди."));
}
function yields(uk){
 const tr=(en,ua)=>uk?ua:en;
 const h=936;
 let s=page('yield','sun',h,tr("Plates per 100 ore","Скільки плит зі 100 одиниць руди"),tr("Compare the same amount of iron or copper ore across five routes.","П’ять способів переробити однакову кількість залізної або мідної руди."));
 let rows=[
   ['blue',50,tr('Direct smelting','Пряма плавка'),tr('2 ore per plate','2 од. руди на плиту')],
   ['sky',100,tr('Wash raw ore','Промити руду'),tr('Arc furnace → 248k caster','Дугова піч → лиття 248k')],
   ['mint',200,tr('Crush, enrich and wash','Подрібнити, збагатити, промити'),tr('Arc furnace → 248k caster','Дугова піч → лиття 248k')],
   ['orange',300,tr('Upgrade the caster','Замінити ливарню'),tr('Same arc line → Space Age','Та сама дугова піч → Space Age')],
   ['sun',337.5,tr('Use calcite after enrichment','Додати кальцит після збагачення'),tr('Space Age melting and casting','Плавка й лиття у Space Age')]
 ];
 for(let a=0;a<=300;a+=100){
   const x=520+a*1.46;
   s+=mono(x,249,a,22,muted)+line('M'+x+' 268V746','#304468',2,.7);
 }
 rows.forEach(([k,v,title,label],i)=>{
   let y=309+i*99,w=1.46*v;
   s+=txt(53,y-5,title,uk?26:28,paper,'start')+txt(53,y+29,label,24,muted,'start',500)+
     rect(520,y-20,w,40,k,6)+rect(520,y-20,w,40,url('hatch'),6)+rect(520+w-5,y-20,5,40,tones[k][0],2)+
     txt(536+w,y+13,uk?String(v).replace('.',','):v,36,tones[k][0],'start',800);
 });
 s+=g(101,799,.82,plates("sun"))+txt(179,791,tr("Each Space Age step adds 50% productivity.","Кожен етап у ливарні Space Age дає +50% продуктивності."),27,sun,'start')+
 txt(179,827,tr("Calcite replaces washing and arc melting after crushing and enrichment.","Кальцит дає змогу пропустити промивання й дугову піч."),24,paper,'start',500);
 return s+footer(h,"sun",tr("Continuous averages, standard casting, no modules, no ore recovery.","Середні значення для стандартного лиття без модулів і повернення руди."));
}
function steel(uk){
 const tr=(en,ua)=>uk?ua:en;
 let h=912;
 let s=page('steel','orange',h,tr('Steel before the first rocket','Сталь до першого запуску'),tr('Feed iron and carbonized coal into two separate Krastorio crushers.','Подайте залізо й карбонізоване вугілля у дві окремі дробарки Krastorio.'));
 function node(x,y,k,art,value,label){
   return badge(x,y,k,art,.91)+txt(x,y+100,value,40,tones[k][0])+(Array.isArray(label) ? txt(x,y+119,label[0],23)+txt(x,y+145,label[1],23):txt(x,y+135,label,26));
 }
 s+=node(230,285,'sky',plates(),'20',tr('Iron plates','Залізних плит'))+
   node(970,285,'orange',ore("coal"),'4',tr('Carbonized coal','Карбонізованого вугілля'));
 s+=arrow('M230 445V516',230,524,sky,true)+arrow('M970 445V516',970,524,orange,true);
 s+=g(150,483,.58,crusher())+g(1050,483,.58,crusher())+
 txt(264,491,'×2',28,sky,'start')+txt(936,491,'×2',28,orange,'end');
 s+=node(230,597,'sky',powder("iron"),'40',tr('Iron powder','Залізного порошку'))+
 node(970,597,'orange',powder("coal"),'8',tr("Crushed carbonized coal",["Подрібненого","карбонізованого вугілля"]));
 s+=right(302,597,490,sky)+line('M899 597H721',orange,5)+p('M730 586L711 597L730 608Z',orange)+
 badge(600,597,"mint",g(-12,-5,.86,powder("iron"))+g(12,8,.82,powder("coal")),1.11)+
 txt(600,701,tr('1 steel blend','1 сталева суміш'),29,mint);
 s+=up('M600 519V377',600,370,sun)+
   g(535,450,.68,furnace())+txt(629,459,tr('Smelt','Плавка'),24,sun,'start');
 s+=rect(408,223,384,135,'#322934',20,1,sun,2)+g(486,291,.98,plates('sun'))+
  txt(556,291,'10',60,sun,'start',800)+txt(557,328,tr('Steel plates','Сталевих плит'),27,paper,'start');
 s+=rect(50,759,1100,50,'#172943',12)+txt(600,793,tr('Carbonize 4 coal in a standard furnace before crushing it.','Перед подрібненням карбонізуйте 4 од. кам’яного вугілля у звичайній печі.'),25,paper);
 return s+footer(h,'orange',tr("After reaching Muluna, you can also use steam crushers.","Після висадки на Мулуні можна використовувати й парові дробарки."));
}

function techCard(k,key){
 const file=path.join(__dirname,"../../graphics/icons","pack-"+key.toLowerCase()+".png");
 const data=fs.readFileSync(file).toString("base64");
 return '<image xmlns:xlink="http://www.w3.org/1999/xlink" x="-47" y="-47" width="94" height="94" xlink:href="data:image/png;base64,'+data+'"/>'+
   circle(36,31,19,k,1,ink,3)+txt(36,39,key,23,ink,"middle",900);
}
function science(uk){
 const h=1030, tr=(en,ua)=>uk?ua:en;
 let s=page('research','iris',h,tr('The path to certification','Шлях до сертифікації'),tr('Four research packs. Totals cover the full route to Convergence ignition.','Чотири наукові пакети. Вказано загальну потребу до запалювання Конвергенції.'));
 let rows=[
 ['W','sun',tr('Engineering sample','Інженерний зразок'),tr('Circuits, engines and steel parts','Електросхеми, двигуни й сталеві деталі'),tr('3,140','3 140'),tr('628 batches × 5','628 партій × 5')],
 ['G','mint',tr('Biological sample','Біологічна проба'),tr('Process alien resin and cryoflux on Gaia.','Переробіть інопланетну смолу й кріофлюкс на Геї.'),tr('3,100','3 100'),tr('310 batches × 10','310 партій × 10')],
 ['Q','sky',tr('Quantum reference','Квантовий еталон'),tr('Each batch takes one reference matrix from Gaia.','Кожна партія потребує еталонної матриці з Геї.'),tr('2,480','2 480'),tr('310 batches × 8','310 партій × 8')],
 ['H','iris',tr('Stability record','Протокол стійкості'),tr('Supply promethium and fusion drives to a nanofactory.','Подайте прометій і термоядерні двигуни на нанофабрику.'),'40',tr('20 batches × 2','20 партій × 2')]
 ];
 rows.forEach(([key,k,title,note,sum,rate],i)=>{
   const y=285+i*124,c=tones[k][0];
   if(i<3) s+=down(116,y+39,y+84,tones[rows[i+1][1]][0]);
   s+=badge(116,y,k,techCard(k,key),.69)+txt(194,y-4,title,32,paper,"start")+txt(194,y+34,note,25,muted,"start",500)+
   txt(1143,y+2,sum,44,c,"end",800)+txt(1143,y+36,rate,23,muted,"end",500);
   if(i<3) s+=line("M194 "+(y+63)+"H1143","#304461",1.5);
 });
 s+=rect(50,758,1100,164,'#231f45',20,1,iris,2)+g(149,839,1.1,wafer())+
 txt(245,804,tr('Singularity lab on a zero-gravity platform','Сингулярна лабораторія на платформі без гравітації'),31,paper,'start')+
 txt(245,854,"40 Q",36,sky,'start',800)+txt(350,854,"+",32,muted)+txt(384,854,"40 H",36,iris,'start',800)+txt(488,854,"+",32,muted)+
 txt(523,854,tr('40 Beetlejuice cards','40 карток Бітлджуса'),36,sun,'start',800)+
 txt(245,894,tr('Certification is included in the totals above.','Ці пакети Q та H уже враховано вище.'),25,muted,'start',500);
 return s+footer(h,"iris",tr("Standard research cost, no lab productivity or optional technologies.","Стандартна вартість, без бонусів лабораторій і додаткових технологій."));
}

function magnet(){
 return line("M-26 -32V6A26 26 0 1 0 26 6V-32",ink,29)+line("M-26 -32V6A26 26 0 1 0 26 6V-32",berry,20)+
  rect(-36,-41,20,21,"metal",2)+rect(16,-41,20,21,"metal",2)+glyph(0,-14,.8,sun);
}
function power(k){
 let s=rect(-33,-33,66,66,"coal",6,1,ink,4)+rect(-26,-26,52,52,k,5);
 for(let i=-20;i<=20;i+=20) s+=rect(i-4,-44,8,12,"metal")+rect(i-4,32,8,12,"metal")+rect(-44,i-4,12,8,"metal")+rect(32,i-4,12,8,"metal");
 return s+p("M0 -20L-15 4H-1L-7 21L17 -5H4L12 -20Z",ink);
}
function matrix(uk){
 const tr=(en,ua)=>uk?ua:en;
 let h=1072,s=page('matrix','sky',h,tr("Reference matrices on Gaia","Еталонні матриці на Геї"),tr("Return one sample to the synthesizer and send the other to the bench.","Один зразок поверніть у синтезатор, а другий передайте на стенд резонансу."));
 function label(x,k,art,title,note){
   return badge(x,301,k,art,.91)+txt(x,396,title,29,tones[k][0])+txt(x,429,note,23,paper,"middle",500);
 }
 s+=label(200,'mint',flask(),tr("1 sample","1 зразок"),tr("Resonance data","Дані про резонанс"))+
  label(605,'sky',g(-15,3,.73,flask())+g(16,-6,.73,flask()),tr("2 samples","2 зразки"),tr("Keep one in the loop","Поверніть один на вхід"))+
  label(1000,'iris',wafer(),tr("4 matrices","4 матриці"),tr("Per bench cycle","За цикл на стенді"));
 s+=right(275,301,526,mint)+txt(401,276,tr("Synthesizer","Синтезатор"),25,mint)+
    right(684,301,925,sky)+txt(804,276,tr("Resonance bench","Стенд резонансу"),24,sky)+txt(804,341,tr("1 sample","1 зразок"),23,paper);
 s+=arrow("M605 450V463Q605 486 582 486H85Q58 486 58 459V326Q58 301 85 301H115",122,301,mint)+
 rect(183,465,294,43,"#123642",19)+txt(330,495,tr("Return 1 sample","Повернення 1 зразка"),23,mint);
 s+=line("M1000 452V517Q1000 539 977 539H178Q160 539 160 557",iris,4)+line("M975 539H1022Q1040 539 1040 557",iris,4);
 const routes=[
  ['sky',techCard('sky','Q'),tr('1 matrix','1 матриця'),tr("8 Q packs","8 пакетів Q"),tr("Quantum research","Квантова наука")],
  ['berry',magnet(),tr('4 matrices','4 матриці'),tr("5 supermagnets","5 супермагнітів"),tr('Bench on Vesta','Стенд на Весті')],
  ['mint',power('mint'),tr('2 matrices','2 матриці'),tr(['6 energy','control units'],['6 блоків','енергоконтролю']),tr("Packaging station","Станція корпусування")],
  ['sun',power('sun')+glyph(27,-27,1,paper),tr('8 matrices','8 матриць'),tr(['10 energy','control units'],['10 блоків','енергоконтролю']),tr("After certification","Після сертифікації")]
 ];
 routes.forEach(([k,art,cost,output,note],i)=>{
    const x=[160,450,750,1040][i],c=tones[k][0];
    s+=line('M'+x+' '+(i===0||i===3?555:539)+'V578',iris,4)+g(x,588,1,p("M-11 -15 L0 3 L11 -15Z",iris))+txt(x,631,cost,27,iris)+badge(x,706,k,art,.83)+(Array.isArray(output) ? txt(x,790,output[0],27,c)+txt(x,816,output[1],25,c) : txt(x,802,output,28,c))+txt(x,849,note,22,paper,'middle',500);
 });
 s+=rect(50,873,1100,96,'#162e49',14)+txt(600,910,tr("Reserve 310 matrices for 2,480 Q packs.","Зарезервуйте 310 матриць на 2 480 квантових еталонів."),28,sky)+
 txt(600,948,tr("78 bench cycles produce 312 matrices, leaving 2 for other recipes.","За 78 циклів стенд видає 312 матриць. Ще 2 залишаться на інші рецепти."),24,paper,"middle",500);
 return s+footer(h,"sky",tr("Only matrix costs are shown. Each recipe also requires other ingredients.","Показано лише витрати матриць. Кожен рецепт має й інші складники."));
}

async function build(){
 for(const uk of [false,true]){
  const dest=path.join(__dirname,uk?"uk":"en");
  fs.mkdirSync(dest,{recursive:true});
  for(const [slug,draw] of Object.entries(charts)){
   const svg=draw(uk);
   fs.writeFileSync(path.join(dest,slug+".svg"),svg+"\n");
   await sharp(Buffer.from(svg),{density:108}).png({compressionLevel:9}).toFile(path.join(dest,slug+".png"));
  }
 }
}
build().catch(err=>{ console.error(err); process.exitCode=1; });
