import sys,importlib
from beast import *
names,fr,out=sys.argv[-3:];ZZ={}
for m in('zoo1','zoo2','zoo3','zoo4','zoo5'):
    try: ZZ.update(importlib.import_module(m).Z)
    except ModuleNotFoundError as e:
        if m not in str(e): raise
F=range(16) if fr=='all' else [int(x) for x in fr.split('+')]
for n in names.split(','): sheet(n,ZZ[n],n[0]=='b',F,os.path.abspath(out),sm=24)
