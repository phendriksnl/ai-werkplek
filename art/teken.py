"""Maak beide 4K-achtergronden met `uv run --with pillow art/teken.py`."""
from pathlib import Path
from math import hypot
from random import Random
from PIL import Image, ImageDraw

for name, accent, mid, light in [
    ("Raaf", "#14e7fd", "#1450c5", "#baffff"),
    ("Flux", "#c681ff", "#662ce5", "#ffcb81"),
]:
    rng = Random(23)
    img = Image.new("RGB", (480, 270))
    for y in range(270):
        for x in range(480):
            v = max(0, 1 - hypot(x-306, y-130)/232)**2
            img.putpixel((x,y), (4+int(v*(10 if name=="Raaf" else 60)),9+int(v*40),20+int(v*90)))
    img = img.resize((3840,2160), Image.Resampling.BICUBIC)
    d = ImageDraw.Draw(img)

    def line(points, color, w=2):
        d.line(points, color, w)

    for i in range(1400):
        x,y = rng.randrange(3840),rng.randrange(2160)
        d.ellipse((x,y,x+2,y+2),rng.choice(["#263457","#162442",mid]))
    for i in range(-19,20):
        y = 1040+i*48
        x = 3060+rng.randrange(15)*48
        side = 1 if i>0 else -1
        end = y+side*48*rng.randrange(1,7)
        color = rng.choice([mid,"#193963","#163050",accent])
        line([(2400,y),(x-abs(end-y),y),(x,end)],color,3)
        d.ellipse((x-9,end-9,x+9,end+9),fill="#070e1c",outline=color,width=3)
    if name=="Raaf":
        # Facetten van snavel, oog, hals en vleugel.
        a,b,c,e,f,g,h,j,k,l,m,n,o,p,q = [
            (1550,1050),(1770,837),(1880,813),(2100,630),(2490,495),
            (2930,660),(3210,962),(2260,911),(1980,956),(1910,1330),
            (2540,1910),(2450,1280),(3090,1560),(2670,842),(2190,1110)]
        for pts,col in [
            ([a,b,c,k],"#17629d"),([a,c,k],"#102c51"),([c,e,f,j],mid),
            ([e,f,g],"#297edf"),([f,g,p],"#173873"),([g,h,p],mid),
            ([p,h,o],"#0b2145"),([p,o,n],"#132f66"),([n,o,m],"#091022"),
            ([j,f,p],"#0d2248"),([j,p,n],"#102e65"),([c,j,q,k],"#060f21"),
            ([k,q,l],"#126598"),([q,j,n],"#0a1a39"),([q,n,m,l],"#0f2244"),
            ([l,n,m],"#0a142a"),([l,q,(2040,1390)],mid),
            ([(1970,860),(2180,825),(2050,910)],accent),
            ([(2030,860),(2110,847),(2055,886)],light)]:
            d.polygon(pts,col)
        for pts in [[a,b,c,e,f,g,h],[k,l,m],[c,j],[p,n,m],[h,o]]:
            line(pts,accent,5)
        for i in range(5):
            line([(2500+i*64,770+i*23),(3080+i*72,380+i*32)],mid,4)
    else:
        for r,color in [(880,mid),(770,accent),(655,mid),(530,light),(390,accent),(225,mid)]:
            x,y = 2410,1040
            pts=[(x-r,y),(x,y-r*.64),(x+r,y),(x,y+r*.64),(x-r,y)]
            for z in range(76,0,-1):
                d.polygon([(u,v+z) for u,v in pts], "#151531" if z!=68 else color)
            d.polygon(pts,"#090e24",outline=color,width=7)
        for i in range(-5,6):
            for j in range(-5,6):
                x,y=2410+(i-j)*18,1040+(i+j)*12
                d.ellipse((x-5,y-5,x+5,y+5),rng.choice([light,accent,mid]))
    img.save(Path(__file__).with_name(name+".jpg"),quality=94,subsampling=0)
