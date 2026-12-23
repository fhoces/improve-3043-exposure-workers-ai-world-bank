# Second computation of the main number, in Python with no library: python3 test/independent_mean.py <folder>
import csv, io, sys, zipfile
W = sys.argv[1]; sc = {r['CensusCode'].zfill(4): float(r['index']) for r in csv.DictReader(open(W + '/out/scores_census.csv'))}
n = 0; s = t = 0.0
with zipfile.ZipFile(W + '/inputs/cps/jul18pub.zip') as z:
    for l in io.TextIOWrapper(z.open(z.namelist()[0]), 'latin-1'):
        if l[179:181].strip() not in ('1', '2'): continue
        o = int(l[859:863]);  k = '%04d' % o
        if o <= 0 or k not in sc: continue
        n += 1
        if 15 <= int(l[121:123]) <= 64: w = int(l[46:56]); s += w * sc[k]; t += w
print('people', n, 'average', s / t)
