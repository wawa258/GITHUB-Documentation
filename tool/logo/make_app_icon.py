"""Draws the CodeNect app icon (linked braces) and writes every Android size.

Run from anywhere:  python tool/logo/make_app_icon.py   (needs Pillow)

The art is on a 108 grid, like Android's adaptive icon: the middle 72 is what
phones show, the rest is spare for their icon shapes and motion.
"""
import random
from pathlib import Path
from PIL import Image, ImageDraw
RES=Path(__file__).resolve().parents[2]/'android/app/src/main/res'
G=108; O=18                      # full grid, offset of the visible 72
h=lambda s:tuple(int(s[i:i+2],16) for i in(1,3,5))+(255,)
INK=h('#0D0620'); DEEP=h('#1A0B3D'); MID=h('#2A1668'); VIO=h('#4B2A9C'); LIL=h('#8F6BFF'); PALE=h('#D9CBFC')
FIRE=[h(c) for c in('#FFF1B8','#FFD36B','#FFC933','#F5A02A','#E8702A','#D9482A','#A8301F')]
LEAF=[h(c) for c in('#F4FFD2','#C9F07A','#97DB45','#6BBF2A','#4A9A22','#357A1C','#245A17')]
BAYER=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
def new(): return Image.new('RGBA',(G,G),(0,0,0,0))
def ramp(cols,t,x,y,d=True):
    t=max(0,min(.9999,t))*(len(cols)-1); i=int(t); f=t-i
    if d and f>(BAYER[(y//2)%4][(x//2)%4]+.5)/16: i+=1
    elif not d and f>.5: i+=1
    return cols[min(i,len(cols)-1)]
def sky(cols,seed=3,stars=26,avoid=None):
    im=new(); p=im.load()
    for y in range(G):
        for x in range(G): p[x,y]=ramp(cols,y/G,x,y)
    r=random.Random(seed)
    for _ in range(stars):
        x,y=r.randrange(2,52)*2,r.randrange(2,40)*2
        if avoid and avoid(x-O,y-O): continue
        c=r.choice([PALE,LIL,LIL,h('#FFE9A0')])
        for a in(0,1):
            for b in(0,1): p[x+a,y+b]=c
    return im
def from_mask(cells,cols,top,bot,ox=0,oy=0,unit=2,light=True):
    """cells: set of unit cells -> shaded, outlined, extruded layer."""
    im=new(); d=ImageDraw.Draw(im)
    def box(cx,cy,c): d.rectangle([O+ox+cx*unit,O+oy+cy*unit,O+ox+cx*unit+unit-1,O+oy+cy*unit+unit-1],fill=c)
    ext=[(0,1),(0,2)]
    body=set(cells); sh=set()
    for e in ext: sh|={(x+e[0],y+e[1]) for x,y in cells}
    allc=body|sh
    for x,y in allc:
        for a in(-1,0,1):
            for b in(-1,0,1): box(x+a,y+b,INK)
    for x,y in sh: box(x,y,VIO)
    for x,y in cells:
        t=(y-top)/max(1,bot-top); c=ramp(cols,t,0,0,False)
        box(x,y,c)
    for x,y in cells:
        if light and (x,y-1) not in cells: box(x,y,cols[0])
    return im
def spans(rows,x0,y0): return {(x0+x,y0+i) for i,r in enumerate(rows) for x,ch in enumerate(r) if ch=='#'}
BR=["....#####","...######","..#######","..#####..","..####...","..####...","..####...","..####...",".#####...","#####....","####.....","#####....",".#####...","..####...","..####...","..####...","..####...","..#####..","..#######","...######","....#####"]
def mirror(r): return [s[::-1] for s in r]

def logo():
    bg=sky([DEEP,MID,h('#3A1F86'),VIO,h('#6A41C4')],seed=11,stars=30,avoid=lambda x,y:8<x<62 and 12<y<58)
    L=spans(BR,4,7); R=spans(mirror(BR),22,7)
    fg=new()
    d=ImageDraw.Draw(fg)
    def b(x,y,w,hh,c): d.rectangle([O+x*2,O+y*2,O+(x+w)*2-1,O+(y+hh)*2-1],fill=c)
    fg.alpha_composite(from_mask(L,FIRE,7,27,light=False)); fg.alpha_composite(from_mask(R,LEAF,7,27,light=False))
    # the link: a spark joined to both braces
    b(8,16,19,3,INK)
    b(8,17,6,1,FIRE[2]); b(21,17,6,1,LEAF[2])
    star=["...#...","..###..",".#####.","#######",".#####.","..###..","...#..."]
    c=spans(star,14,14)
    for x,y in c:
        for a,e in((-1,0),(1,0),(0,-1),(0,1)): b(x+a,y+e,1,1,INK)
    for x,y in c: b(x,y,1,1,h('#FFF8DC') if abs(x-17)+abs(y-17)<2 else (FIRE[1] if y<=17 else FIRE[2]))
    return bg,fg

SIZES={'mdpi':1,'hdpi':1.5,'xhdpi':2,'xxhdpi':3,'xxxhdpi':4}
ADAPTIVE="""<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""
def one_color(fg):
    """The themed icon (Android 13+): only the coloured parts, in one colour."""
    im=new(); src,dst=fg.load(),im.load()
    for y in range(G):
        for x in range(G):
            if src[x,y][3] and src[x,y] not in (INK,VIO): dst[x,y]=(255,255,255,255)
    return im
def shaped(icon,size,radius):
    k=4; mask=Image.new('L',(size*k,size*k),0)
    ImageDraw.Draw(mask).rounded_rectangle([0,0,size*k-1,size*k-1],radius=int(size*k*radius),fill=255)
    out=icon.resize((size,size),Image.LANCZOS); out.putalpha(mask.resize((size,size),Image.LANCZOS)); return out
def main():
    bg,fg=logo(); full=bg.copy(); full.alpha_composite(fg)
    icon=full.crop((O,O,O+72,O+72)).resize((1152,1152),0)
    for name,scale in SIZES.items():
        d=RES/f'mipmap-{name}'; n=int(108*scale)
        # The art's pixels are 2x2, so half size keeps them whole at 1.5x.
        half=lambda im: im.resize((54,54),0).resize((n,n),0)
        half(bg).convert('RGB').save(d/'ic_launcher_background.png',optimize=True)
        half(fg).save(d/'ic_launcher_foreground.png',optimize=True)
        half(one_color(fg)).save(d/'ic_launcher_monochrome.png',optimize=True)
        shaped(icon,int(48*scale),.22).save(d/'ic_launcher.png',optimize=True)
        shaped(icon,int(48*scale),.5).save(d/'ic_launcher_round.png',optimize=True)
    d=RES/'mipmap-anydpi-v26'; d.mkdir(exist_ok=True)
    for f in ('ic_launcher.xml','ic_launcher_round.xml'): (d/f).write_text(ADAPTIVE,encoding='utf-8')
    icon.resize((512,512),Image.LANCZOS).convert('RGB').save(Path(__file__).with_name('codenect_icon_512.png'),optimize=True)
if __name__=='__main__': main()
