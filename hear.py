# compare what was heard with the sentence
import sys,re,glob,subprocess,difflib,time
import numpy as np
from faster_whisper import WhisperModel
d,s,o=sys.argv[1:4]
W=WhisperModel('large-v3-turbo',device='cpu',compute_type='int8',cpu_threads=4)
n=lambda x:re.sub(r'[\W_]','',x.lower())
t0=time.time();c={'same':0,'differs':0,'silent':0,'missing':0}
with open(o,'w',encoding='utf-8') as R:
    for line in open(s,encoding='utf-8').read().splitlines():
        i,l,t=line.split('|',2);f=glob.glob(f'{d}/{i}.*');k='missing';q=0;h='';sec=0
        if f:
            a=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f[0],'-ac','1','-ar','16000','-f','s16le','-'],capture_output=True).stdout,np.int16).astype(np.float32)/32768
            sec=len(a)/16000
            if len(a)<3200 or np.sqrt((a**2).mean())<1e-3: k='silent'
            else:
                for b in (1,5):
                    g=''.join(x.text for x in W.transcribe(a,language=l,beam_size=b,condition_on_previous_text=False)[0]).strip()
                    r=difflib.SequenceMatcher(None,n(t),n(g)).ratio()
                    if r>=q: q,h=r,g
                    if q==1: break
                k='same' if q==1 else 'differs'
        c[k]+=1;print(i,l,k,f'{q:.2f}','%.1fs'%sec,t,h,sep='\t',file=R)
print(c,'seconds',round(time.time()-t0))
