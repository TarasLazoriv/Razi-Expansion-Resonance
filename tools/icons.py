"""Draw the original Resonance badges, science vials and cover. Requires Pillow."""
from pathlib import Path
from math import cos, sin, pi
from PIL import Image, ImageDraw, ImageFilter, ImageFont
base = Path(__file__).resolve().parents[1]
folder = base / "graphics/icons"
folder.mkdir(exist_ok=True, parents=True)
dark = "#081925"
white = "#f7ffff"
palettes = [("#86531b","#ffab32","#fff4aa"),("#126341","#58df76","#d0ff9f"),
            ("#13658f","#39dafb","#bdfff8"),("#773a93","#ce85fc","#fff1ff"),
            ("#a53216","#ff6235","#ffd3a6")]
def start():
    global im, d
    im = Image.new("RGBA", (512,512))
    d = ImageDraw.Draw(im)
def xy(points):return [(round(i*8),round(j*8)) for i,j in points]
def line(seq,c,w=1):d.line(xy(seq),fill=c,width=round(w*8),joint="curve")
def poly(seq,c):d.polygon(xy(seq),fill=c)
def box(x,y,x2,y2,c,r=0):d.rounded_rectangle(xy([(x,y),(x2,y2)]),round(8*r),fill=c)
def dot(x,y,r,c):d.ellipse(xy([(x-r,y-r),(x+r,y+r)]),fill=c)
def ring(x,y,r,c,w=2,lo=0,hi=360):
    d.arc(xy([(x-r,y-r),(x+r,y+r)]),lo,hi,fill=c,width=round(w*8))
def radial(x,y,r,a):return (x+r*cos(a),y+r*sin(a))
def shape(x,y,r,n=6,phase=pi/6):return [radial(x,y,r,i*pi*2/n+phase) for i in range(n)]
def stone(x,y,r,p):
    pts=shape(x,y,r,6,pi/6)
    poly(pts,dark)
    pts=shape(x,y,r*.89)
    for i,col in enumerate([p[1],p[0],p[0],p[1],p[2],p[1]]):
        poly([pts[i-1],pts[i],(x-2,y-2)],col)
    line(pts[2:5],p[2],.8)
def badge(style,p):
    for r,c in [(31,dark),(29.4,"#657887"),(27.2,"#253341"),(24.6,p[0]),(23.7,dark)]:
        poly(shape(32,32,r,8,pi/8),c)
    line(shape(32,32,29,8,pi/8)[3:7],"#c0d3d9",1)
    for i in range(4):
        x,y=radial(32,32,24.7,i*pi/2)
        dot(x,y,1.45,p[1])
    if style in ("matrix","resonance","report","sim-batch","conductor"):
        for shift in [8,4,0]:
            pts=[(32,12+shift),(53,24+shift),(32,36+shift),(11,24+shift)]
            poly(pts,p[0] if shift else "#407783")
            line(pts+[pts[0]],p[1] if shift else p[2],2)
        for i in range(3):
            for j in range(3):dot(32+(i-j)*5,18+(i+j)*3,1.55,white if i==j else p[1])
        if style=="report":
            for y in [26,32,38]:line([(23,y),(40,y)],white,1.7)
        if style in ("resonance","sim-batch"):ring(32,32,20,white,1.5,320,500)
    elif style in ("packaging","processor","control","ecu","final"):
        for i in [20,26,32,38,44]:
            line([(i,12),(i,52)],"#e8b477",3)
            line([(12,i),(52,i)],"#e8b477",3)
        box(15,15,49,49,p[0],4);box(17,17,47,47,"#48676d",3);box(19,19,45,45,dark,3)
        if style in ("control","ecu","final"):
            poly([(34,20),(23,35),(31,35),(28,45),(42,29),(34,29)],p[1])
            line([(34,21),(24,34),(32,34)],p[2],1)
        else:
            for i in [22,33]:
                for j in [22,33]:
                    box(i,j,i+9,j+9,p[1],1)
                    line([(i,j+8),(i,j),(i+7,j)],p[2],1)
    elif style in ("seed","crystal","nucleation"):
        for a,b,r in [(22,36,10),(42,35,10),(32,26,14)]:stone(a,b,r,p)
        line([(41,11),(41,24)],white,1.6);line([(35,17),(47,17)],white,1.6)
    elif style in ("magnetics","magnet","wire"):
        for cx,cy,w,col in [(32,32,18,p[0]),(32,31,18,p[1]),(32,31,16,p[2])]:
            ring(cx,cy,18,col,2 if col==p[2] else 9,-25,205)
        for x in [14,41]:
            box(x,16,x+9,28,"#97aab5",1);box(x,16,x+9,19,white,1)
        stone(32,29,7,p)
        if style=="wire":line([(20,47),(46,16)],white,3)
    else:
        for j in [0,120,240]:ring(32,32,20,p[1],3,j,j+95)
        ring(32,32,14,p[2],1)
        if style=="certification":line([(21,31),(30,40),(45,22)],white,5)
        else:stone(32,32,10,p)
    dot(46,47,5,dark);dot(46,47,3,p[1]);dot(45,46,1,white)
def finish(path,sz):
    im.resize((sz,sz), Image.Resampling.LANCZOS).save(path,optimize=True)
for i,name in enumerate("packaging resonance magnetics control certification processor matrix reseed seed nucleation crystal sim-batch report magnet ecu conductor wire field final".split()):
    start();p=palettes[[0,2,4,3,1,2,2,3,1,3,0,4,1,2,0,3,0,4,4][i]]
    badge(name,p)
    finish(folder/("rxr-"+name+".png"),128 if i<5 else 64)
for i,s in enumerate("wgqh"):
    start();p=palettes[i]
    box(21,3,43,16,dark,4);box(22,7,42,27,dark)
    for r,c in [(24,dark),(22,"#a3bac7"),(20,"#213948"),(18,p[0])]:dot(32,37,r,c)
    box(25,12,39,28,"#345766",2)
    dot(32,38,17,p[1]);dot(32,39,13,p[0])
    box(22,4,42,15,"#688695",2);box(23,5,41,8,white,1);box(23,10,41,13,p[1])
    if i==0:
        for j in range(8):line([radial(32,39,7,j*pi/4),radial(32,39,12,j*pi/4)],p[2],4)
        ring(32,39,9,p[2],5)
    if i==1:
        poly([(24,47),(23,38),(28,32),(42,28),(40,40),(36,45),(27,47)],p[2])
        line([(22,49),(37,34)],p[0],2)
    if i==2:
        for a in [24,32,40]:
            for b in [31,39,47]:dot(a,b,2.4,p[2])
    if i==3:
        ring(32,39,10,p[2],3);dot(32,39,6,dark);line([(20,43),(44,35)],white,1.7)
    ring(32,37,20,white,1.9,194,240)
    finish(folder/("pack-"+s+".png"),64)
start()
box(0,0,64,64,dark)
for i in range(2,64,4):
    for j in range(2,65,4):dot(i,j,.12,"#317585")
for i in range(31,0,-1):
    w=1-i/31
    dot(32,31,i,(int(8+13*w),int(25+66*w),int(37+68*w)))
for i in range(72):
    a=i*pi/36
    line([radial(32,31,28,a),radial(32,31,29.6 if i%3==0 else 28.6,a)],"#9aaec0",.23)
for i in range(4):
    p=palettes[i]
    ring(32,31,26,p[1],.6,i*90+5,i*90+85)
    ring(32,31,19,p[2],1.5,i*90+26,i*90+90)
    x,y=radial(32,31,25.8,(i+.5)*pi/2)
    stone(x,y,5,p)
for r,c in [(16,dark),(14,"#a7fff0"),(13,"#0c5662"),(10,"#57f1e8"),(9,dark)]:dot(32,31,r,c)
stone(32,31,7,palettes[0])
for j in (0,180):ring(32,31,22,"#ffbc6b",.6,j-17,j+17)
finish(base/"thumbnail.png",256)
