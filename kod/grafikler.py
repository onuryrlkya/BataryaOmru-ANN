import zipfile,os,pandas as pd,numpy as np,matplotlib.pyplot as plt,glob
from pathlib import Path
from urllib.request import urlretrieve
base=Path(__file__).resolve().parents[1]
rev='3a77c7d513126e921896315038d0f8f2645e440d'
archive=base/('severson_'+rev+'.zip')
if not archive.exists():
    urlretrieve('https://codeload.github.com/petermattia/revisit-severson-et-al/zip/'+rev,archive)
def read(i,f):
 return pd.read_csv(base/'sonuclar'/i.lstrip('_')/(f+'.csv'))
plt.rcParams.update({'font.family':'DejaVu Serif','font.size':9,'axes.spines.top':False,'axes.spines.right':False})
def save(name):
 plt.tight_layout();plt.savefig(base/'rapor'/'kaynak'/(name+'.png'),dpi=220);plt.close()
z=zipfile.ZipFile(archive); q=np.loadtxt(z.open(next(x for x in z.namelist() if x.endswith('/train/cell1.csv'))),delimiter=',')[:,:49]
j=500;x=np.arange(2,51);a=q[j]*1000
plt.figure(figsize=(6.2,2.35));plt.plot(x,a,'o',ms=3,color='#256376',label='Ölçüm');plt.plot(x,np.polyval(np.polyfit(x,a,1),x),color='#9e5229',label='Doğrusal eğilim');plt.plot(x[[0,-1]],a[[0,-1]],'--',color='#555555',label='İki uç');plt.legend(fontsize=8);plt.xlabel('Çevrim');plt.ylabel('Kapasite (mAh)');save('egim')
d=read('_v2','tahmin');d=d[d.model=='Eğim'];print(d.groupby(['group','cell']).agg({'true':'first','predicted':'mean'}).head())
fig,axs=plt.subplots(1,2,figsize=(6.2,2.75),sharey=True)
for ax,(g,b) in zip(axs,d.groupby('group')):
 t=b.groupby('cell').mean(numeric_only=True);print(g,t.true.min(),t.true.max(),t.predicted.max(),(t.predicted-t.true).mean())
 ax.scatter(t.true,t.predicted,s=11,color='#216075');ax.plot([0,2400],[0,2400],'--',color='#777777');ax.set(title='Test '+g[-1],xlabel='Gerçek ömür (çevrim)',xticks=[0,1000,2000])
axs[0].set_ylabel('Tahmin (çevrim)');save('scatter')
h=read('_v3','epoch');fig,axs=plt.subplots(1,2,figsize=(6.2,2.45))
for ax,m in zip(axs,['tanh 16','relu 8+4']):
 b=h[h.model==m];ax.plot(b.epoch,b.train,label='Eğitim',color='#226071');ax.plot(b.epoch,b.validation,label='Doğrulama',color='#a0522d');ax.set(title=m,xlabel='Epoch');ax.legend(fontsize=8)
axs[0].set_ylabel('MAE (çevrim)');save('curve')
print(read('_v4','secim').groupby(['opt','epoch']).MAE.min())
print(read('_v2','ozet').query("model=='Eğim'"))
