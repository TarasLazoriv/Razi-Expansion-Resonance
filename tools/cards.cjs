// Original Resonance tech cards. Run with the same Sharp setup as machine_art.cjs.
const sharp = require("sharp");
const path = require("node:path");

const packs = {
  w: ["#532608", "#d5780b", "#ffc451", "#fff4b3"],
  g: ["#064832", "#129665", "#57ef9a", "#c9ffb4"],
  q: ["#053354", "#067eaa", "#45dafa", "#c8faff"],
  h: ["#381554", "#9347c6", "#d78cff", "#ffe2ff"],
};
const repeat = (n, fn) => Array.from({length:n}, (_,i) => fn(i)).join("");
const line = (d,c,w) => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linejoin="round"/>`;
const rect = (x,y,w,h,c,r=0) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${c}" rx="${r}"/>`;
const disk = (x,y,r,c) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/>`;
const grad = (id,colors) => `<linearGradient id="${id}" x1="0" x2=".86" y1="0" y2="1">` +
  colors.map((c,i)=>`<stop offset="${i/(colors.length-1)}" stop-color="${c}"/>`).join("")+"</linearGradient>";

function symbol(id, color, inset) {
  if (id === "w") return repeat(8,i=>`<g transform="rotate(${i*45})">${rect(-1.75,-10,3.5,4,color,.4)}</g>`) +
    disk(0,0,7.8,color)+disk(0,0,3.4,inset);
  if (id === "g") return `<path fill="${color}" d="M-7 6Q-13-7 8-10Q12 11-5 8Z"/>` +
    line("M-9 11L5 -6M-2 2L-3 -4M-3 4L5 3",inset,1.8);
  if (id === "q") return repeat(3,i=>`<ellipse rx="4.4" ry="10.2" transform="rotate(${i*60})" stroke="${color}" stroke-width="1.7" fill="none"/>`) +
    disk(0,0,2.6,color);
  return disk(0,0,8.8,color)+disk(0,0,5.2,inset)+
    `<ellipse rx="11.7" ry="3.3" transform="rotate(-33)" stroke="${color}" stroke-width="1.55" fill="none"/>`+
    line("M-5 5L6 -2",color,1.7);
}

function card(id, [shade,mid,light,glint]) {
  const edge = "M-16 -23L-13 -26H14L17 -23V9L14 12V24L12 26H-14L-17 23V-4L-15 -6Z";
  const board = (c,dx,dy) => `<path d="${edge}" fill="${c}" transform="translate(${dx} ${dy})"/>`;
  const traces = "M-13 -20V4L-7 10V15M12 -20V3L6 9V14M-7 3L-2 8V12M6 3L2 7V16";
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="512" height="512">
    <defs>
      ${grad("pcb",[glint,light,mid,shade,mid])}
      ${grad("metal",["#fff0cf","#aa9981","#413a35","#c1b29b","#3c3531"])}
      ${grad("pin",["#ffffdc","#f6bd6b","#844722","#ffdc85"])}
    </defs>
    <g transform="matrix(1 .15 -.37 .99 31 31)">
      <path d="${edge}" transform="translate(1.3 1.4)" fill="#130e12" stroke="#110c0a" stroke-width="3"/>
      ${board("#584132",1.6,1.4)+board("url(#metal)",.9,.65)+board(shade,0,0)}
      <g transform="scale(.94 .95)">${board("url(#pcb)",0,0)}</g>
      ${line("M-15 -8V-22L-12 -25H13",glint,1.1)}
      ${line("M-16 -2V22L-13 25H-11",light,1.3)}
      ${line(traces,shade,3)+line(traces,"#ffc367",1.2)}
      ${rect(-12.3,-19.9,24.8,25.2,"#160f0a",2)}
      ${rect(-12.4,-20.7,24,24.8,"url(#metal)",2)}
      ${rect(-11.3,-19.5,21.8,22.5,"#0c1116",1.2)}
      ${line("M-10 0V-18H9",shade,1)}
      <g transform="translate(-.4 -8.2)">${symbol(id,light,"#141b22")}</g>
      ${repeat(4,i=>disk(-10+i*6.3,-22.6,1.35,"#4a2918")+disk(-10.3+i*6.3,-22.85,.88,"url(#pin)"))}
      ${repeat(2,i=>`<g transform="translate(${i?13.7:-14.1} -17)">${repeat(4,j=>rect(-1.15,j*4.9,2.3,2.6,"#251d18",.4)+rect(-1.1,j*4.9,1.9,.82,"#efce96"))}</g>`)}
      ${repeat(3,i=>rect(-14,8+3*i,3.6,2,"#161514",.4)+rect(-14,8+3*i,1,1.8,"#efc9a3"))}
      ${rect(7,9,5.4,6.4,"#0e1218",.7)+rect(7.7,9.6,4,1,light)+disk(10,12.6,1.15,"url(#pin)")}
      ${rect(-11.6,16.1,22.6,9.4,"#251912",.65)}
      ${repeat(6,i=>rect(-10.8+i*3.7,17,2.65,i===2?5.4:8.3,"url(#pin)",.45))}
    </g></svg>`;
}
async function main() {
  for (const [id,colors] of Object.entries(packs)) {
    await sharp(Buffer.from(card(id,colors))).resize(64,64).png().toFile(
      path.resolve(__dirname,"../graphics/icons/pack-"+id+".png"));
  }
}
main().catch(err=>{console.error(err);process.exitCode=1;});
