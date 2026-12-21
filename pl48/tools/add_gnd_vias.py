import pcbnew, math, os
from collections import defaultdict
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PCB=os.path.join(ROOT,"pl48.kicad_pcb")
def MM(v): return pcbnew.FromMM(v)
for iteration in range(4):
    board=pcbnew.LoadBoard(PCB)
    pcbnew.ZONE_FILLER(board).Fill(board.Zones())
    polys={}
    for z in board.Zones():
        if z.GetNetname()=="GND": polys[z.GetLayer()]=z.GetFilledPolysList(z.GetLayer())
    pads=defaultdict(list); segs=defaultdict(list); vias=[]
    for fp in board.GetFootprints():
        for pad in fp.Pads():
            if pad.GetNetname()=="GND": continue
            bb=pad.GetBoundingBox()
            r=(pcbnew.ToMM(bb.GetX()),pcbnew.ToMM(bb.GetY()),pcbnew.ToMM(bb.GetRight()),pcbnew.ToMM(bb.GetBottom()))
            for i in range(int(r[0]//5)-1,int(r[2]//5)+2):
                for j in range(int(r[1]//5)-1,int(r[3]//5)+2): pads[(i,j)].append(r)
    for t in board.GetTracks():
        if t.GetClass()=="PCB_VIA":
            p=t.GetPosition(); vias.append((pcbnew.ToMM(p.x),pcbnew.ToMM(p.y),t.GetNetname()))
        elif t.GetNetname()!="GND":
            a,b=t.GetStart(),t.GetEnd()
            s=(pcbnew.ToMM(a.x),pcbnew.ToMM(a.y),pcbnew.ToMM(b.x),pcbnew.ToMM(b.y),pcbnew.ToMM(t.GetWidth())/2)
            for i in range(int(min(s[0],s[2])//5)-1,int(max(s[0],s[2])//5)+2):
                for j in range(int(min(s[1],s[3])//5)-1,int(max(s[1],s[3])//5)+2): segs[(i,j)].append(s)
    def segd(px,py,x1,y1,x2,y2):
        dx,dy=x2-x1,y2-y1; L=dx*dx+dy*dy
        u=0 if L==0 else max(0,min(1,((px-x1)*dx+(py-y1)*dy)/L))
        return math.hypot(px-(x1+u*dx),py-(y1+u*dy))
    def ok(x,y):
        key=(int(x//5),int(y//5))
        for a,b,c,d in pads.get(key,()):
            if a-0.5<x<c+0.5 and b-0.5<y<d+0.5: return False
        for x1,y1,x2,y2,hw in segs.get(key,()):
            if segd(x,y,x1,y1,x2,y2)<hw+0.5: return False
        for vx,vy,net in vias:
            if abs(x-vx)<3 and abs(y-vy)<3 and math.hypot(x-vx,y-vy)<(2.5 if net=="GND" else 1.0): return False
        return True
    net=[n for n in board.GetNetInfo().NetsByName().values() if n.GetNetname()=="GND"][0]
    added=0; y=3.0
    while y<97:
        x=3.0
        while x<117:
            pt=pcbnew.VECTOR2I(MM(x),MM(y))
            if polys[pcbnew.F_Cu].Contains(pt) and polys[pcbnew.B_Cu].Contains(pt) and ok(x,y):
                v=pcbnew.PCB_VIA(board); v.SetPosition(pt)
                v.SetWidth(MM(0.5)); v.SetDrill(MM(0.25)); v.SetLayerPair(pcbnew.F_Cu,pcbnew.B_Cu)
                v.SetNet(net); board.Add(v); vias.append((x,y,"GND")); added+=1
            x+=0.635
        y+=0.635
    print(f"iter {iteration}: added {added}",flush=True)
    board.Save(PCB)
    if added==0: break
