# Rechnet Kollisionen in Einbaulage (STATIC) und auf dem Einschubweg (SWEEP: Teil wird gegen die
# Montagerichtung verschoben, jeder Treffer > 0,5 mm3 wird mit Weg in mm und Volumen in mm3 gemeldet).
# Erwartet (gewollt): ledc x ledprof (Rastnasen), covR/covL-Sweeps bis ca. 6 mm (Rastzungen),
# lid x pots (Fase des Korbs in der Senkung, Korb sitzt ca. 0,5 mm hoeher), modR/modL x deck < 1 mm3 (Beruehrung),
# GN 1/2 modR x board (Zapfen durch die Platinenloecher; der Platinen-Dummy hat keine Loecher).
import sys, itertools, os, numpy as np, trimesh, manifold3d as m3
def load(p):
    if not os.path.exists(p) or os.path.getsize(p)==0: return None
    t=trimesh.load(p)
    mesh=m3.Mesh(vert_properties=np.asarray(t.vertices,dtype=np.float32), tri_verts=np.asarray(t.faces,dtype=np.uint32))
    mf=m3.Manifold(mesh)
    return mf
def vol(a,b,off=(0,0,0)):
    return (a.translate(off) ^ b).volume()
OUT=sys.argv[1] if len(sys.argv)>1 else 'out'
gs=['16','12']
for g in gs:
  for L in ['apple','braun','riffel']:
    for lt in ['false','true']:
      P={}
      for p in "frame lid gn modR modL covR covL board postR postL spacerR bendR bendL bar ledc ledprof sensor deck cap pots".split():
        f=f'{OUT}/{g}_{L}_{lt}_{p}.stl'
        if not os.path.exists(f): f=f'{OUT}/{g}_{L}_false_{p}.stl'
        x=load(f)
        if x is not None and not x.is_empty(): P[p]=x
      print(f'== GN1/{g[1]} {L} lite={lt}  parts={len(P)}', flush=True)
      for a,b in itertools.combinations(P,2):
        if {a,b} <= {'gn','ledprof'}: continue
        v=vol(P[a],P[b])
        if v>0.5: print(f'  STATIC {a} x {b}: {v:.1f} mm3')
      tl = g=='12'
      sweeps=[('modR',(0,0,1) if tl else (1,0,0),['frame','lid','gn']),
              ('modL',(0,0,1) if tl else (-1,0,0),['frame','lid','gn']),
              ('covR',(1,0,0),['modR','frame','board']),('covL',(-1,0,0),['modL','frame']),
              ('postR',(0,0,1),['modR','spacerR','covR','frame','lid']),
              ('lid',(0,0,1),['frame','gn','modR','modL']),('gn',(0,0,1),['frame']),
              ('deck',(0,0,1),['lid','frame','modR','modL','sensor','pots','postR','postL']),
              ('cap',(0,0,1),['deck','lid']),('sensor',(0,0,1),['lid','gn'])]
      ds=[0.3,0.6,1,1.5,2,3,4,5,6,8,10,13,16,20,25,30,40,50,60,70,80,100,120]
      for p,d,others in sweeps:
        if p not in P: continue
        for o in others:
          if o not in P: continue
          hits=[(s,vol(P[p],P[o],tuple(s*c for c in d))) for s in ds]
          hits=[(s,v) for s,v in hits if v>0.5]
          if hits: print(f'  SWEEP {p} along {d} vs {o}: '+', '.join(f'{s}:{v:.0f}' for s,v in hits[:8]))
