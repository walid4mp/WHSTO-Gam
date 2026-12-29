import sys,time,importlib;from core import *
_,names,out,sc,sm=sys.argv;ZZ={}
for m in('s1','s2','s3','s4','s5'):
    if os.path.exists(m+'.py'): ZZ.update(importlib.import_module(m).Z)
os.makedirs(out,exist_ok=True)
for n in names.split(','):
    t=time.time();r=ZZ[n]() or {};r.setdefault('el',math.radians(3.6 if n.endswith('_far') else 7));r['sm']=int(sm);r['scale']=float(sc);t1=time.time();af=r.pop('after',None);shoot(os.path.abspath(f'{out}/{n}.png'),**r);af and af(os.path.abspath(f'{out}/{n}.png'));print('TIME',n,round(t1-t),round(time.time()-t1))
