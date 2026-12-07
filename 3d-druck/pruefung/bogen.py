# Auswertung bogen.sh: richtig gesteckt nur Quetschrippen (gleiches Volumen an allen Stellen),
# verdreht deutlich mehr (Rippe trifft Huelse), Spiegelteile gleich.
import sys, os, trimesh
OUT=sys.argv[1]; bad=0
def v(f):
    p=f'{OUT}/{f}.stl'
    if not os.path.exists(p) or os.path.getsize(p)==0: return 0.0
    try: return abs(trimesh.load(p).volume)
    except Exception: return 0.0
for g in ['16','12']:
  for L in ['apple','braun','riffel']:
    k=f'{g}_{L}'; ok=[v(f'{k}_{w}') for w in ['A_post','A_bend','B_bend','B_bar']]
    wr=[v(f'{k}_{w}') for w in ['A_postWrong','B_barflip']]
    sym=[v(f'{k}_{w}') for w in ['bendsym','postsym']]
    cab=v(f'{k}_cable')
    err=[]
    if max(ok)-min(ok) > 0.5: err.append('Huelse sitzt nicht ueberall gleich')
    if min(wr) < max(ok) + 5: err.append('verdreht steckbar')
    if sym[1] > 0.5: err.append('Pfosten links/rechts verschieden')
    if sym[0] > 130: err.append('Ecke links/rechts verschieden')   # GN 1/6: nur das Kabelloch (~115 mm3)
    if cab > 0.1: err.append(f'Kabelloch verdeckt ({cab:.1f} mm3)')
    bad+=len(err)
    print(f'GN1/{g[1]} {L:6s} richtig {ok[0]:5.1f} mm3 | verdreht {min(wr):5.1f} mm3 | {"OK" if not err else ", ".join(err)}')
sys.exit(1 if bad else 0)
