import re,json,os
TXT=os.environ.get('MEVZUAT_TXT','txt')
NOTE=re.compile(r'\((?:Değişik|Ek|Mülga|İptal|Yeniden düzenleme|Yeniden|Ek fıkra|Başlık|Ek cümle|Değişik cümle|Değişik fıkra|Ek bent|Değişik bent|Mülga fıkra|Mülga bent|Değişik birinci|Ek birinci|Değişik ikinci|Ek ikinci|Değişik üçüncü|Ek üçüncü|İptal\s*:)[^()]*(?:\([^()]*\)[^()]*)*\)',re.I)
HEAD=re.compile(r'(?m)^\s*((?:GEÇİCİ|EK|Geçici|Ek)\s+)?[Mm][Aa][Dd][Dd][Ee]\s+(\d+(?:\s*/\s*[A-ZÇĞİÖŞÜ])?)\s*\.?\s*[-–—]')
def parse(n):
    t=open(os.path.join(TXT,f'{n}.txt')).read()
    ms=list(HEAD.finditer(t))
    arts={}
    for i,m in enumerate(ms):
        end=ms[i+1].start() if i+1<len(ms) else len(t)
        pre=(m.group(1) or '').strip().upper()
        num=re.sub(r'\s','',m.group(2))
        key=(pre+' ' if pre else '')+num
        body=t[m.end():end]
        arts.setdefault(key,body)
    return arts
def repealed(body):
    b=body.strip()
    if not re.match(r'\(?\s*(?:\[?\d+\]?\s*)?\(?\s*(Mülga|İptal)',b[:40],re.I): return False
    r=NOTE.sub('',b); r=re.sub(r'\[\d+\]|\(\d+\)|\s','',r)
    return len(r)<25
if __name__=='__main__':
    for n in ['5237','5271']:
        a=parse(n);rep=[k for k,v in a.items() if repealed(v)]
        print(n,len(a),len(rep),rep[:40])
