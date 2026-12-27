// Regenerate Resonance industrial sprites with Node and sharp. No source images are needed.
const sharp = require("sharp")
const path = require("node:path")
const fs = require("node:fs")
const destination = path.resolve(__dirname, "../graphics")
for (const dir of ["machines", "icons"]) fs.mkdirSync(path.join(destination, dir), {recursive:true})

const metal = {
  steel: ["#c8d1ca","#7c898e","#454d56","#21232a","#5d6061"],
  iron: ["#67757c","#414953","#252b34","#14181c","#373f44"],
  copper: ["#ffd995","#d98b4a","#99512a","#562717","#ab5a27"],
  brass: ["#ffe2a8","#cca355","#644827","#3d291c","#986835"],
  carbon: ["#424951","#23292f","#101519","#080b10","#282e32"],
  enamel: ["#7dd5c7","#398994","#235362","#183542","#3d8e8e"],
  coil: ["#ffebc8","#ff8c35","#b44e24","#471f18","#f27e32"]
}
const gradient = (k,c) => '<linearGradient id="'+k+'" x1="20%" y1="0%" x2="70%" y2="100%">'+
  c.map((s,i)=>'<stop offset="'+[0,.25,.6,.89,1][i]+'" stop-color="'+s+'"/>').join("")+'</linearGradient>'
const defs = Object.entries(metal).map(([k,c])=>gradient(k,c)).join("")+
  '<radialGradient id="core"><stop stop-color="#d5fff1"/><stop offset=".29" stop-color="#57ffc9"/><stop offset=".76" stop-color="#00bab0"/><stop offset="1" stop-color="#003642" stop-opacity="0"/></radialGradient>'
const fill = c=>c[0]==="#"||c==="none"?c:"url(#"+c+")"
const box = (x,y,w,h,c="iron",r=3,a="#0e1014",s=1.5)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill(c)}" stroke="${a}" stroke-width="${s}"/>`
const disc = (x,y,r,c="steel",a="#111416",s=1)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${fill(c)}" stroke="${a}" stroke-width="${s}"/>`
const line = (d,c,w)=>`<path d="${d}" stroke="${fill(c)}" fill="none" stroke-width="${w}" stroke-linecap="round"/>`
const group = (t,s)=>`<g transform="${t}">${s}</g>`
const at=(x,y,s)=>group("translate("+x+" "+y+")",s)
const many=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join("")
const repeat=(n,fn)=>many(n,i=>group("rotate("+(360*i/n)+")",fn(i)))
const screw=(x,y)=>disc(x,y,4,"carbon")+disc(x-.6,y-1,2.85,"steel")+line("M"+(x-2)+" "+y+"l3 -2","#303535",1)
const vent=(x,y,s=7)=>at(x,y,box(-2,-2,27,s*5+3,"carbon")+many(s,i=>box(0,5*i,23,3,"steel",1,"none",0)))
const pipe=(d,c)=>line(d,"#101014",13)+line(d,c,10)+at(-1,-2,line(d,"#ffffff50",2))
const base=r=>box(-r,-r+6,2*r,2*r,"carbon",13)+box(-r,-r,2*r,2*r,"steel",13)+
  box(-r+5,-r+4,2*r-10,2*r-9,"iron",10)+box(-r+13,-r+12,2*r-26,2*r-25,"carbon",8)+
  repeat(4,()=>screw(r-9,r-9)+at(-r+21,-r+3,many(5,i=>line("M"+(7*i)+" 0l-3 4","#b68b42",2.8))))
const lamp=(x,y,on)=>box(x-2,y-2,18,10,"carbon",2)+box(x,y,14,5,on?"#81ffdf":"#f4b432",1,"none")
function packager(){
  return base(87)+box(-57,-76,114,144,"iron",8)+
    pipe("M-58 65H-74V23Q-74 8 -60 8","copper")+pipe("M54 61H74V10","steel")+
    vent(-82,-68,10)+vent(59,-66,9)+
    box(-35,-71,70,133,"carbon",2)+many(15,i=>box(-32,-65+8*i,64,7,"steel",1))+
    many(4,i=>at(0,-59+i*33,box(-26,-12,52,24,"enamel",3)+
      box(-11,-9,22,18,"carbon",2)+many(5,j=>box(-8+j*3.8,-7,2,14,"brass",0,"none"))+
      many(2,j=>box(j*36-21,-8,6,15,"copper",1))))+
    [-1,1].map(i=>at(i*49,0,box(-12,-77,24,151,"copper",5)+box(-7,-72,14,143,"iron",3)+
      box(-4,-66,8,129,"steel",2)+screw(0,-71)+screw(0,67))).join("")+
    box(-64,-9,128,23,"carbon",5)+box(-65,-16,130,22,"copper",5)+box(-58,-11,116,9,"steel")+
    box(-64,-21,24,30,"steel",4)+box(40,-21,24,30,"steel",4)+disc(52,-6,8,"carbon")+
    disc(52,-7,6,"copper")+disc(-52,-6,8,"carbon")+disc(-52,-7,6,"copper")+
    box(-41,59,82,26,"copper",4)+vent(-34,64,3)+box(-4,63,39,17,"iron",3)+screw(25,71)
}
function press(p,on){
  const x=on?28*Math.sin(p):0, y=on?6*Math.cos(2*p):0
  return at(x,y,box(-21,-18,42,49,"carbon",6)+box(-23,-25,46,45,"steel",5)+
    box(-19,-20,38,38,"copper",4)+disc(0,-2,15,"iron")+disc(0,-3,10,"steel")+
    disc(0,-4,7,"carbon")+disc(0,-4,4,on?"#59fce6":"#dc9e33")+
    box(-11,17,22,9,"brass",2)+screw(-14,-15)+screw(14,12))+
    lamp(1,69,on)
}
function bench(){
  return base(148)+
    repeat(4,()=>at(0,-127,box(-55,-16,110,34,"iron",6)+box(-21,-13,42,28,"copper",3)+
      vent(-48,-10,4)+vent(26,-10,4)+box(-16,-9,32,17,"carbon",3)))+
    repeat(4,()=>at(105,-105,box(-27,-26,54,62,"carbon",7)+box(-25,-32,50,58,"steel",6)+
      box(-20,-28,40,49,"iron",5)+disc(0,0,18,"copper")+disc(0,-2,14,"steel")+disc(0,-3,10,"carbon")+
      many(6,i=>box(-6,-10+2.4*i,12,1.3,"copper",0,"none"))+screw(-16,-23)+screw(16,-23)))+
    disc(0,0,123,"carbon")+disc(0,-6,121,"iron")+disc(0,-7,114,"steel")+disc(0,-7,110,"carbon")+
    at(0,-7,repeat(24,i=>box(-10,-110,20,30,i%3?"iron":"copper",3)+box(-7,-107,14,24,"steel",2)+
      many(4,k=>box(-7,-103+k*5,14,3,"carbon",1,"none"))))+
    disc(0,-7,84,"enamel")+disc(0,-7,81,"iron")+disc(0,-7,75,"carbon")+
    at(0,-7,repeat(12,()=>box(-13,-73,26,32,"iron",4)+box(-9,-69,18,25,"copper",3)+
      many(4,k=>box(-8,-65+5*k,16,3,"brass",1,"none"))))+
    disc(0,-7,48,"steel")+disc(0,-7,43,"carbon")+disc(0,-7,36,"enamel")+disc(0,-7,32,"carbon")+
    at(0,-7,repeat(8,()=>screw(0,-39)))+
    repeat(4,()=>group("rotate(45)",box(-19,-146,38,66,"iron",5)+box(-13,-142,26,53,"steel",5)+
      box(-9,-136,18,39,"copper",4)+box(-6,-131,12,28,"carbon",2)+screw(0,-95)))
}
function pulse(p,on){
  const signal=on?"#69ffeb":"#ffaa43"
  const r=on?25+9*Math.cos(p):11
  return at(0,-7,group("rotate("+(p*180/Math.PI)+")",repeat(12,i=>
    box(-7,-81,14,4,on&&i%3!==0?signal:"#34575c",2,"none")))+
    disc(0,0,r,"core","none")+disc(0,0,r*.55,"none",on?"#acfff4":"#2caa99",2))+
    repeat(4,()=>lamp(-7,-130,on)+group("rotate(45)",box(-4,-129,8,21,signal,2,"none")))
}
// A pair of brass steam cylinders flank a hot-air blower and its heater bank.
function dryer(){
 return base(57)+
  pipe("M-43 30 V-31 Q-43 -44 -31 -44 H31 Q43 -44 43 -31 V30","copper")+
  many(2,i=>at(i?43:-43,-5,
    box(-11,-28,22,56,"carbon",6)+box(-9,-26,18,50,"brass",6)+
    many(4,j=>box(-11,-21+j*12,22,5,"steel",1))+
    box(-6,22,12,9,"copper",2)+screw(0,-28)))+
  at(0,-9,disc(0,3,38,"carbon")+disc(0,0,38,"steel")+disc(0,0,34,"enamel")+
    disc(0,0,28,"carbon")+repeat(8,()=>disc(0,-31,1.9,"brass")))+
  box(-39,26,78,23,"steel",5)+box(-35,28,70,17,"carbon",3)+
  many(2,i=>at(i?29:-29,37,screw(0,0)))
}
function blower(p,on){
 const rotor=group("rotate("+(p*30/Math.PI)+")",repeat(6,()=>
   '<path d="M-4 -5 Q-16 -16 -6 -24 Q6 -26 10 -20 Q1 -17 3 -6 Z" fill="url(#steel)" stroke="#0b1114" stroke-width="1.4"/>'))
 return at(0,-9,disc(0,0,26,on?"coil":"iron")+rotor+disc(0,0,9,"brass")+screw(0,0))+
  many(2,i=>box(-21,31+7*i,42,4,on?"coil":"iron",1,"none"))+lamp(-7,45,on)
}
function svg(w,body){
 return Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${w}" viewBox="${-w/2} ${-w/2} ${w} ${w}"><defs>${defs}</defs>${body}</svg>`)
}
async function make(name,w,body,run,r){
 const out=path.join(destination,"machines",name)
 await sharp(svg(w,body)).png().toFile(out+".png")
 const shadow='<g opacity=".48">'+box(-r+9,-r-1,r*2+20,r*2+9,"#000000",16,"none")+'</g>'
 await sharp(svg(w,shadow)).png().toFile(out+"-shadow.png")
 await sharp(svg(w,run(0,false))).png().toFile(out+"-idle.png")
 const led = name==="rxr-electric-dryer" ? box(-7,45,14,5,"#ffffff",1,"none")
   : name==="rxr-packager"
   ? box(1,69,14,5,"#ffffff",1,"none")
   : repeat(4,()=>box(-7,-130,14,5,"#ffffff",1,"none")+
       group("rotate(45)",box(-4,-129,8,21,"#ffffff",2,"none")))
 await sharp(svg(w,led)).png().toFile(out+"-status.png")
 const frames=Array.from({length:24},(_,i)=>({input:svg(w,run(i*Math.PI/12,true)),left:(i%6)*w,top:Math.floor(i/6)*w}))
 await sharp({create:{width:6*w,height:4*w,channels:4,background:"#00000000"}}).composite(frames).png().toFile(out+"-work.png")
 await sharp(svg(2*r+16,body+run(0,true))).resize(64,64).png().toFile(path.join(destination,"icons",name+".png"))
}
async function render(){
 await make("rxr-electric-dryer",192,dryer(),blower,57)
 await make("rxr-packager",256,packager(),press,87)
 await make("rxr-matrix-bench",384,bench(),pulse,148)
}
render().catch(err=>{ console.error(err); process.exitCode=1 })
