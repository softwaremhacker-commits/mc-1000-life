import pcbnew, math, heapq, os, sys
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PCB=os.path.join(ROOT,"pl48.kicad_pcb")
def MM(v): return pcbnew.FromMM(v)
board=pcbnew.LoadBoard(PCB)
# obstacles F layer
pads=[]; segs=[]; goals=[]
for fp in board.GetFootprints():
    for pad in fp.Pads():
        if pad.GetNetname()=="GND": continue
        bb=pad.GetBoundingBox(); pads.append((pcbnew.ToMM(bb.GetX()),pcbnew.ToMM(bb.GetY()),pcbnew.ToMM(bb.GetRight()),pcbnew.ToMM(bb.GetBottom())))
for t in board.GetTracks():
    if t.GetClass()=="PCB_VIA":
        p=t.GetPosition()
        if t.GetNetname()=="GND": goals.append((pcbnew.ToMM(p.x),pcbnew.ToMM(p.y)))
        else: pads.append((pcbnew.ToMM(p.x)-0.25,pcbnew.ToMM(p.y)-0.25,pcbnew.ToMM(p.x)+0.25,pcbnew.ToMM(p.y)+0.25))
    elif t.GetNetname()!="GND" and t.GetLayer()==pcbnew.F_Cu:
        a,b=t.GetStart(),t.GetEnd(); segs.append((pcbnew.ToMM(a.x),pcbnew.ToMM(a.y),pcbnew.ToMM(b.x),pcbnew.ToMM(b.y),pcbnew.ToMM(t.GetWidth())/2))
def segd(px,py,x1,y1,x2,y2):
    dx,dy=x2-x1,y2-y1; L=dx*dx+dy*dy; u=0 if L==0 else max(0,min(1,((px-x1)*dx+(py-y1)*dy)/L))
    return math.hypot(px-(x1+u*dx),py-(y1+u*dy))
def blocked(x,y):
    for a,b,c,d in pads:
        if a-0.19<x<c+0.19 and b-0.19<y<d+0.19: return True
    for x1,y1,x2,y2,hw in segs:
        if min(x1,x2)-0.5<x<max(x1,x2)+0.5 and min(y1,y2)-0.5<y<max(y1,y2)+0.5 and segd(x,y,x1,y1,x2,y2)<hw+0.19: return True
    return False
starts=[(float(sys.argv[1]),float(sys.argv[2]))]
step=0.1
goalset=set((round(x/step),round(y/step)) for x,y in goals)
start=(round(starts[0][0]/step),round(starts[0][1]/step))
# A* to nearest goal cell (check exact goal proximity)
openq=[(0,start)]; came={start:None}; cost={start:0}
found=None
while openq:
    _,cur=heapq.heappop(openq)
    cx,cy=cur[0]*step,cur[1]*step
    if any(math.hypot(cx-gx,cy-gy)<0.3 for gx,gy in goals if abs(cx-gx)<0.4 and abs(cy-gy)<0.4):
        found=cur; break
    for dx,dy in [(1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)]:
        nb=(cur[0]+dx,cur[1]+dy); nx,ny=nb[0]*step,nb[1]*step
        if not(1<nx<139 and 1<ny<104): continue
        if nb not in came and blocked(nx,ny): continue
        nc=cost[cur]+math.hypot(dx,dy)*step
        if nb not in cost or nc<cost[nb]:
            cost[nb]=nc; came[nb]=cur
            h=min(math.hypot(nx-gx,ny-gy) for gx,gy in goals[::7])
            heapq.heappush(openq,(nc+h,nb))
print('found',found)
if found:
    path=[]; cur=found
    while cur: path.append((cur[0]*step,cur[1]*step)); cur=came[cur]
    path.reverse(); path[0]=starts[0]
    # simplify collinear
    simp=[path[0]]
    for i in range(1,len(path)-1):
        a,b,c=simp[-1],path[i],path[i+1]
        if abs((b[0]-a[0])*(c[1]-b[1])-(b[1]-a[1])*(c[0]-b[0]))>1e-6: simp.append(b)
    simp.append(path[-1])
    net=[n for n in board.GetNetInfo().NetsByName().values() if n.GetNetname()=="GND"][0]
    for (x1,y1),(x2,y2) in zip(simp,simp[1:]):
        tr=pcbnew.PCB_TRACK(board); tr.SetStart(pcbnew.VECTOR2I(MM(x1),MM(y1))); tr.SetEnd(pcbnew.VECTOR2I(MM(x2),MM(y2)))
        tr.SetWidth(MM(0.3)); tr.SetLayer(pcbnew.F_Cu); tr.SetNet(net); board.Add(tr)
    board.Save(PCB); print('segments',len(simp)-1,simp)
