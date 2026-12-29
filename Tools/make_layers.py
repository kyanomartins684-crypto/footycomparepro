#!/usr/bin/env python3
import os, struct, zlib, math

OUT_DIR = "/Users/kyano/Documents/FootyComparePro/Resources/AppIcon.icon/Layers"
S = 1024

def chunk(ctype, data):
    c = ctype + data
    return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)

def make_idat(raw_rows):
    raw = b"".join(b"\x00" + row for row in raw_rows)
    return chunk(b"IDAT", zlib.compress(raw))

def build_rgba(layer):
    buf = bytearray(S * S * 4)
    def set_px(x, y, r, g, b, a=255):
        i = (y * S + x) * 4
        buf[i] = r; buf[i+1] = g; buf[i+2] = b; buf[i+3] = a
    def rgba(x, y):
        i = (y * S + x) * 4
        return (buf[i], buf[i+1], buf[i+2], buf[i+3])
    def fill_circle_alpha(cx, cy, r, r0, g0, b0, alpha):
        cx=int(cx); cy=int(cy); r=int(r)
        r0=int(r0); g0=int(g0); b0=int(b0)
        r2 = r*r
        y0 = max(0, cy-r); y1 = min(S, cy+r+1)
        x0 = max(0, cx-r); x1 = min(S, cx+r+1)
        for y in range(y0, y1):
            dy = y - cy
            dy2 = dy*dy
            if dy2 > r2: continue
            maxdx = int(math.isqrt(r2 - dy2))
            for x in range(max(0, cx-maxdx), min(S, cx+maxdx+1)):
                dx = x - cx
                t = max(0.0, min(1.0, 1.0 - math.hypot(dx,dy)/r))
                a = int(alpha * t * 255)
                if a == 0: continue
                i = (y * S + x) * 4
                cur = buf[i+3]/255.0
                nr = int(r0*a/255.0*(1-cur) + buf[i]*cur)
                ng = int(g0*a/255.0*(1-cur) + buf[i+1]*cur)
                nb = int(b0*a/255.0*(1-cur) + buf[i+2]*cur)
                buf[i]=nr; buf[i+1]=ng; buf[i+2]=nb; buf[i+3]=255
    def fill_polygon(pts, r0, g0, b0, a=255):
        xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
        minx=int(min(xs)); maxx=int(max(xs)); miny=int(min(ys)); maxy=int(max(ys))
        n=len(pts)
        for y in range(miny, maxy+1):
            inter=[]
            for i in range(n):
                x1,y1=pts[i]; x2,y2=pts[(i+1)%n]
                if y1==y2: continue
                if min(y1,y2) <= y < max(y1,y2):
                    xv = x1 + (y-y1)*(x2-x1)/(y2-y1)
                    inter.append(xv)
            inter.sort()
            for i in range(0, len(inter)-1, 2):
                x0i=int(inter[i]); x1i=int(inter[i+1])
                for x in range(x0i, x1i+1):
                    if 0<=x<S and 0<=y<S:
                        set_px(x, y, r0, g0, b0, a)
    def fill_polygon_alpha(pts, r0, g0, b0, alpha):
        xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
        minx=int(min(xs)); maxx=int(max(xs)); miny=int(min(ys)); maxy=int(max(ys))
        n=len(pts)
        for y in range(miny, maxy+1):
            inter=[]
            for i in range(n):
                x1,y1=pts[i]; x2,y2=pts[(i+1)%n]
                if y1==y2: continue
                if min(y1,y2) <= y < max(y1,y2):
                    xv = x1 + (y-y1)*(x2-x1)/(y2-y1)
                    inter.append(xv)
            inter.sort()
            for i in range(0, len(inter)-1, 2):
                x0i=int(inter[i]); x1i=int(inter[i+1])
                for x in range(x0i, x1i+1):
                    if 0<=x<S and 0<=y<S:
                        i3=(y*S+x)*4
                        cur=buf[i3+3]/255.0
                        nr=int(r0*alpha*(1-cur)+buf[i3]*cur)
                        ng=int(g0*alpha*(1-cur)+buf[i3+1]*cur)
                        nb=int(b0*alpha*(1-cur)+buf[i3+2]*cur)
                        buf[i3]=nr; buf[i3+1]=ng; buf[i3+2]=nb; buf[i3+3]=255
    def draw_line(x0,y0,x1,y1,r0,g0,b0,width=1):
        r0=int(r0); g0=int(g0); b0=int(b0)
        x0=int(x0); y0=int(y0); x1=int(x1); y1=int(y1)
        dx=abs(x1-x0); dy=abs(y1-y0)
        sx=1 if x0<x1 else -1; sy=1 if y0<y1 else -1
        err=dx-dy
        x,y=x0,y0
        half=(width-1)//2
        while True:
            for wy in range(-half, half+1):
                for wx in range(-half, half+1):
                    xx=x+wx; yy=y+wy
                    if 0<=xx<S and 0<=yy<S:
                        set_px(xx, yy, r0, g0, b0)
            if x==x1 and y==y1: break
            e2=2*err
            if e2>-dy: err-=dy; x+=sx
            if e2<dx: err+=dx; y+=sy
    def draw_polygon_outline(pts, r0, g0, b0, width=1):
        n=len(pts)
        for i in range(n):
            x1,y1=pts[i]; x2,y2=pts[(i+1)%n]
            draw_line(x1,y1,x2,y2,r0,g0,b0,width)

    # Background: navy-to-dark-blue radial gradient
    cx=int(S*0.5); cy=int(S*0.56)
    inner=(20,48,120); outer=(8,14,40)
    maxd = S*0.72
    for y in range(S):
        dy=y-cy
        for x in range(S):
            dx=x-cx
            dist= math.hypot(dx,dy) / maxd
            t=min(max(dist,0.0),1.0)
            r=int(inner[0] + (outer[0]-inner[0])*t)
            g=int(inner[1] + (outer[1]-inner[1])*t)
            b=int(inner[2] + (outer[2]-inner[2])*t)
            set_px(x, y, r, g, b)

    if layer == "Background":
        pass
    elif layer == "Mid":
        # football ball
        ball_r=300; ball_cx=int(S*0.5); ball_cy=int(S*0.5+40)
        for y in range(max(0,ball_cy-ball_r), min(S,ball_cy+ball_r+1)):
            dy=y-ball_cy
            dy2=dy*dy
            if dy2>ball_r*ball_r: continue
            maxdx=int(math.isqrt(ball_r*ball_r - dy2))
            for x in range(max(0,ball_cx-maxdx), min(S,ball_cx+maxdx+1)):
                dx=x-ball_cx
                nz=math.hypot(dx,dy)/ball_r
                shade=1.0 - nz*0.35
                r=int(170*shade); g=int(182*shade); b=int(196*shade)
                set_px(x, y, r, g, b)
        fill_circle_alpha(ball_cx, ball_cy, ball_r, 255, 255, 255, 0.13)
        def pentagon_pts(center, r):
            cx,cy=center
            cx=int(cx); cy=int(cy); r=int(r)
            return [(cx+r*math.cos(-math.pi/2 + (2*math.pi/5)*i), cy+r*math.sin(-math.pi/2 + (2*math.pi/5)*i)) for i in range(5)]
        draw_polygon_outline(pentagon_pts((ball_cx,ball_cy), 55), 20, 25, 45, 5)
        fill_polygon(pentagon_pts((ball_cx,ball_cy), 51), 30, 35, 60, 64)
        R=120
        for i in range(5):
            a = -math.pi/2 + (2*math.pi/5)*i + 0.2
            p=(ball_cx+R*math.cos(a), ball_cy+R*math.sin(a))
            draw_polygon_outline(pentagon_pts(p, 42), 20, 25, 45, 4)
    elif layer == "Foreground":
        # faint ball silhouette + gold crown
        ball_r=300; ball_cx=int(S*0.5); ball_cy=int(S*0.5+40)
        for y in range(max(0,ball_cy-ball_r), min(S,ball_cy+ball_r+1)):
            dy=y-ball_cy
            dy2=dy*dy
            if dy2>ball_r*ball_r: continue
            maxdx=int(math.isqrt(ball_r*ball_r - dy2))
            for x in range(max(0,ball_cx-maxdx), min(S,ball_cx+maxdx+1)):
                dx=x-ball_cx
                nz=math.hypot(dx,dy)/ball_r
                shade=1.0 - nz*0.35
                r=int(170*shade); g=int(182*shade); b=int(196*shade)
                cur = rgba(x,y)[3]
                k = 0.18
                nr=int(r*k + (buf[(y*S+x)*4])* (1-k) * (cur/255.0))
                ng=int(g*k + (buf[(y*S+x)*4+1])* (1-k) * (cur/255.0))
                nb=int(b*k + (buf[(y*S+x)*4+2])* (1-k) * (cur/255.0))
                set_px(x, y, nr, ng, nb, 255)
        # crown
        crown_cx=int(S*0.5); crown_cy=ball_cy - ball_r - 110
        def crown_pts(cx,cy,w,h):
            return [
            (cx-w, cy+ h*0.2),
            (cx-w*0.78, cy - h*0.62),
            (cx-w*0.6, cy - h*0.3),
            (cx-w*0.42, cy - h*0.66),
            (cx-w*0.24, cy - h*0.34),
            (cx, cy - h*0.7),
            (cx+w*0.24, cy - h*0.34),
            (cx+w*0.42, cy - h*0.66),
            (cx+w*0.6, cy - h*0.3),
            (cx+w*0.78, cy - h*0.62),
            (cx+w, cy+ h*0.2),
            (cx+w*0.5, cy+ h*0.25),
            (cx+w*0.5, cy+ h),
            (cx-w*0.5, cy+ h),
            (cx-w*0.5, cy+ h*0.25),
            (cx-w, cy+ h*0.2),
            ]
        crown = crown_pts(crown_cx, crown_cy, 88, 120)
        fill_polygon(crown, 210, 170, 40, 255)
        draw_polygon_outline(crown, 150, 110, 15, 3)
        band=[
            (crown_cx-88*0.7, crown_cy+ 120*0.2),
            (crown_cx+88*0.7, crown_cy+ 120*0.2),
            (crown_cx+88*0.62, crown_cy+ 120*0.38),
            (crown_cx-88*0.62, crown_cy+ 120*0.38),
        ]
        fill_polygon(band, 180, 140, 30, 255)
        draw_polygon_outline(band, 140, 95, 10, 2)
        fill_polygon_alpha([(crown_cx-20,crown_cy-90),(crown_cx+20,crown_cy-90),(crown_cx+14,crown_cy-60),(crown_cx-14,crown_cy-60)], 255,240,170, 0.35)

    # composite RGBA -> RGB, blending with black
    rows=[]
    for y in range(S):
        row=bytearray(S*3)
        base=y*S*4
        for x in range(S):
            i=base+x*4
            a=buf[i+3]
            r=buf[i]; g=buf[i+1]; b=buf[i+2]
            if a<255:
                k=a/255.0
                r=int(r*k); g=int(g*k); b=int(b*k)
            row[x*3]=r; row[x*3+1]=g; row[x*3+2]=b
        rows.append(bytes(row))
    return rows

def save_png(filename, layer):
    idat = make_idat(build_rgba(layer))
    IHDR = chunk(b"IHDR", struct.pack(">IIBBBBB", S, S, 8, 2, 0, 0, 0))
    IEND = chunk(b"IEND", b"")
    png = b"\x89PNG\r\n\x1a\n" + IHDR + idat + IEND
    path = os.path.join(OUT_DIR, filename)
    with open(path,"wb") as f:
        f.write(png)
    print("wrote", path, os.path.getsize(path), "bytes")

os.makedirs(OUT_DIR, exist_ok=True)
for name, layer in [("Background.png","Background"), ("Mid.png","Mid"), ("Foreground.png","Foreground")]:
    save_png(name, layer)
print("layers done")
