# Second check, by an agent that did not write the programs. The occupation scores and the averages are computed again, from the crosswalk
# and the survey file, without the output of code/. Then: what each choice made after seeing the authors' figures gives, who is left out
# by the one-row rule of the authors' program (ISCO SOC.do line 38), and why the match is close but not to the last digit.
# Run: python3 -I test/second_check.py <folder>      (needs pandas, and R with readxl to open the .xls crosswalk)
import csv, io, subprocess, sys, tempfile, zipfile
import numpy as np, pandas as pd
W = sys.argv[1]; pkg = W + '/inputs/package/'
with tempfile.TemporaryDirectory() as t:
    r = ('a<-commandArgs(TRUE);x<-readxl::read_excel(a[1],"2010 SOC to ISCO-08",col_types="text",.name_repair="minimal")[,c(1,4)];'
         'names(x)<-c("soc","isco");write.csv(x,a[2],row.names=FALSE,na="")')
    subprocess.run(['Rscript', '-e', r, pkg + 'ISCO_SOC_Crosswalk.xls', t + '/cw.csv'], check=True, capture_output=True)
    cw = pd.read_csv(t + '/cw.csv', dtype=str)
cw['soc'] = cw.soc.str.strip(); cw['isco'] = pd.to_numeric(cw.isco)
ai = pd.read_stata(pkg + 'SOCAIOE.dta')[['SOC_1', 'CensusCode', 'AIOE']]
d = cw.merge(ai, left_on='soc', right_on='SOC_1'); kept, allr = [], []
for k, g in d.groupby('isco'):
    g = g.sort_values('soc'); fill = g.AIOE.sum() / len(g); g = g.assign(AIOE=g.AIOE.fillna(fill)); g = g[g.AIOE != 0]
    if not len(g): continue
    m = g.AIOE.mean(); kept.append((g.CensusCode.iloc[0], m)); allr += [(c, m, a) for c, a in zip(g.CensusCode, g.AIOE)]
K = pd.DataFrame(kept, columns=['cc', 'm']); A = pd.DataFrame(allr, columns=['cc', 'm', 'own']); lo, hi = K.m.min(), K.m.max()
def index(f, col):
    s = f[f.cc.fillna('') != ''].groupby('cc')[col].mean(); return {c.zfill(4): 100 * (v - lo) / (hi - lo) for c, v in s.items()}
rule, every, own = index(K, 'm'), index(A, 'm'), index(A, 'own')
print(f'SCORES. International codes {len(K)}; ends {lo:.4f} and {hi:.4f}. Rows of the crosswalk with a score: {len(A)}; kept by the rule: {len(K)}.')
print(f'US Census codes with a score: {len(rule)} under the rule, {len(every)} with every row kept.')
pos = dict(occ=(860, 4), hh=(47, 10), family=(583, 10), longitudinal=(593, 10), rotation=(603, 10), final=(613, 10), veterans=(623, 10),
           composited=(846, 10), age=(122, 2), sex=(129, 2), hga=(137, 2), mlr=(180, 2), size=(107, 1), metro=(105, 1), city=(104, 1))
with zipfile.ZipFile(W + '/inputs/cps/jul18pub.zip') as z:
    rows = [[int(l[a - 1:a - 1 + n].strip() or -1) for a, n in pos.values()] for l in io.TextIOWrapper(z.open(z.namelist()[0]), 'latin-1')]
P = pd.DataFrame(rows, columns=list(pos)); P = P[P.occ > 0]; P['occ'] = P.occ.map('{:04d}'.format); E = P[P.mlr.isin([1, 2])]
x, y = E.occ.isin(rule), E.occ.isin(every)
print(f'\nWHO IS LEFT OUT. Employed people in the file {len(E)}; in the average {x.sum()}; left out {(~x).sum()} ({(~x).mean():.1%}), of whom '
      f'{(y & ~x).sum()} ({(y & ~x).mean():.1%}) by the one-row rule and {(~y).sum()} ({(~y).mean():.1%}) because their Census code has no score in any row.')
def mean(sc, w, p=E, pick=None):
    q = p[p.occ.isin(sc) & p.age.between(15, 64)]; w = w[q.index]; v = q.occ.map(sc)
    if pick is not None: k = pick(q); v, w = v[k], w[k]
    return (v * w).sum() / w.sum()
print('\nTHE AVERAGE UNDER EACH CHOICE, July 2018 (authors 62.750122)')
print(f'  household weight                        {mean(rule, E.hh):.4f}   used')
for n in ('final', 'composited', 'family', 'longitudinal', 'rotation', 'veterans'): print(f'  {n + " weight":38}  {mean(rule, E[n]):.4f}')
print(f'  no weight                               {mean(rule, E.hh * 0 + 1):.4f}')
print(f'  everyone with a job code ({P.occ.isin(rule).sum()} people)  {mean(rule, P.hh, P):.4f}')
print(f'  every scored code, the group score      {mean(every, E.hh):.4f}   (composited person weight {mean(every, E.composited):.4f})')
print(f'  every scored code, its own US score     {mean(own, E.hh):.4f}   (composited person weight {mean(own, E.composited):.4f})')
raw = lo + mean(rule, E.hh) / 100 * (hi - lo); print(f'  ends of the scale as printed in the paper (-2.67 and 1.58)  {100 * (raw + 2.67) / (1.58 + 2.67):.4f}')
print('GROUPS (they do not enter the average above)')
print('  rural (authors 56.6858): no metropolitan size class %.4f used; GTMETSTA = 2 %.4f; central city status 3 %.4f' % tuple(
      mean(rule, E.hh, pick=f) for f in (lambda q: q['size'] == 0, lambda q: q.metro == 2, lambda q: q.city == 3)))
print('  primary (authors 28.4838), last grade 4, 6 or 8: %.4f, %.4f used, %.4f' % tuple(mean(rule, E.hh, pick=lambda q, t=t: q.hga.between(32, t)) for t in (32, 33, 34)))
print('  secondary (authors 46.8273), first grade 5, 7 or 9: %.4f, %.4f used, %.4f' % tuple(mean(rule, E.hh, pick=lambda q, t=t: q.hga.between(t, 39)) for t in (33, 34, 35)))
a = {r['item']: float(r['authors']) for r in csv.DictReader(open(W + '/out/checks.csv'))}
G = {'average': lambda q: q.age > 0, 'women': lambda q: q.sex == 2, 'men': lambda q: q.sex == 1, 'urban': lambda q: q['size'] != 0, 'rural': lambda q: q['size'] == 0,
     'age_15_24': lambda q: q.age <= 24, 'age_25_34': lambda q: q.age.between(25, 34), 'age_35_64': lambda q: q.age >= 35, 'edu_none': lambda q: q.hga == 31,
     'edu_primary': lambda q: q.hga.between(32, 33), 'edu_secondary': lambda q: q.hga.between(34, 39), 'edu_post': lambda q: q.hga >= 40}
print('\nWHY NOT TO THE LAST DIGIT. The weight has four decimals in the public file. Largest gap to the authors over the twelve averages:')
for n, w in (('as published', E.hh / 1e4), ('rounded to a whole number', (E.hh / 1e4).round()), ('decimals cut off', np.floor(E.hh / 1e4))):
    print(f'  {n:28} {max(abs(mean(rule, w, pick=f) - a[k]) for k, f in G.items()):.7f}   average {mean(rule, w):.6f}')
u = {r['CensusCode'].zfill(4): float(r['index']) for r in csv.DictReader(open(W + '/out/scores_census.csv'))}
bad = [c for c in set(u) | set(rule) if abs(u.get(c, 1e9) - rule.get(c, -1e9)) > 1e-6]
ok = not bad and x.sum() == int(a['sample_size']) and abs(mean(rule, np.floor(E.hh / 1e4)) - a['average']) < 1e-5
print(f'\nScores of code/01_scores.R that differ from these: {len(bad)} of {len(u)}\n' + ('PASSED' if ok else 'FAILED')); sys.exit(not ok)
