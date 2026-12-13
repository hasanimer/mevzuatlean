import re,html,subprocess,sys,json,os
LAWS="5237 5271 5275 5320 5326 3713 2313 6136 5549 5607 5352 5395 6284 3628 4483 5651 5726 6706 5816 2559 2803 6222 5846 3167 2911 4208 5237 7499 3359 1774 5188 4458 1481 5682 5841 2937 7242 5441 6638 6545 765 5442".split()
def fetch(n,tur=1):
    best=''
    for ter in (5,3,4):
        for _ in range(3):
            r=subprocess.run(['curl','-sL','-m','60','-A','Mozilla/5.0',f'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}&MevzuatNo={n}&MevzuatTertip={ter}'],capture_output=True)
            t=r.stdout.decode('utf-8','ignore')
            t=html.unescape(re.sub(r'<[^>]+>',' ',re.sub(r'(?s)<(script|style).*?</\1>','',t)))
            if len(t)>3000: break
        if len(re.findall(r'(?i)madde\s+\d+',t))>len(re.findall(r'(?i)madde\s+\d+',best)): best=t;bt=ter
        if best and ter==5: break
    return best
if __name__=='__main__':
    os.makedirs('txt',exist_ok=True)
    for n in dict.fromkeys(LAWS):
        if os.path.exists(f'txt/{n}.txt'): continue
        t=fetch(n)
        open(f'txt/{n}.txt','w').write(t)
        print(n,len(t),len(re.findall(r'(?i)madde\s+\d+',t)),re.sub(r'\s+',' ',t)[:0])
