import re,json,os,glob
from parse import parse,NOTE
NAMES={'Ceza Muhakemeleri Usulü Kanun':'1412','Meşhud Suçların Muhakeme Usulü':'3005','Meşhut Suçların Muhakeme Usulü':'3005','Kaçakçılığın Men ve Takibi':'1918','Hukuk Usulü Muhakemeleri Kanun':'1086','Türk Ceza Kanunu':'5237','Ceza Muhakemesi Kanunu':'5271','Ceza ve Güvenlik Tedbirlerinin İnfazı':'5275','Kabahatler Kanunu':'5326','Terörle Mücadele Kanunu':'3713','Adlî Sicil Kanunu':'5352','Adli Sicil Kanunu':'5352','Hukuk Muhakemeleri Kanunu':'6100','Türk Ticaret Kanunu':'6102','Kaçakçılıkla Mücadele Kanunu':'5607','Ateşli Silahlar':'6136','Çocuk Koruma Kanunu':'5395','Türk Medenî Kanunu':'4721','Türk Medeni Kanunu':'4721','Borçlar Kanunu':'6098','İcra ve İflâs Kanunu':'2004','Askerî Ceza Kanunu':'1632','Askeri Ceza Kanunu':'1632','Polis Vazife':'2559','Gümrük Kanunu':'4458','Anayasa Mahkeme':'AYM','Anayasa Düzen':'AYM','Anayasa Değişik':'AYM','Devlet Memurları Kanunu':'657','Tebligat Kanunu':'7201','İdari Yargılama Usulü':'2577','Bankacılık Kanunu':'5411','Sermaye Piyasası Kanunu':'6362','Vergi Usul Kanunu':'213'}
MULGA={'765':'Mülga 765 sayılı TCK','1412':'Mülga 1412 sayılı CMUK','647':'Mülga 647 sayılı Cezaların İnfazı Hk. Kanun','4422':'Mülga 4422 sayılı Çıkar Amaçlı Suç Örgütleri Kanunu','3005':'3005 Meşhut Suçlar','4208':'4208 (Kara para, mülga değişik)','2253':'Mülga 2253 sayılı Suça Sürüklenen Çocuklar Hk.','5726':'5726'}
MULGA_LAW={'765','1412','647','4422','2253','3005','2845'}  # 2845 DGM Kanunu
SEP=r"(?:\s*,\s*|\s+ve\s+|\s+ila\s+|\s+veya\s+|\s*-\s*)"
NUM=r"\d{1,4}(?:/[A-Z])?(?:\.|\s?'?(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü|ıncı))?"
REF=re.compile(r"((?:"+NUM+SEP+r")*"+NUM+r")\s*(?:\([^)]*\)\s*)?madde\w*",re.I)
LAWNO=re.compile(r"(\d{3,4})\s+sayılı",re.I)
def clean(body):
    # Gövde ilk "\xa0"da kesilir (ardından sonraki maddenin kenar başlığı gelir). Baştaki "\xa0" ayraç değildir:
    # "MADDE 36 –\xa0(Mülga: ...)" gibi başlıklarda gövdeyi boş bırakır, madde yürürlükte görünürdü.
    return body.lstrip(' \t\r\n\xa0').split('\xa0')[0]
# Tek işlemlik mülga notu: "(Mülga: g/a/y - K/m md.)" ya da "(Mülga: ...; Aynen kabul: ... md.)". Notta başka işlem
# ("; Yeniden düzenleme", "; Değiştirilerek kabul") varsa madde yeniden düzenlenmiştir ve yürürlüktedir (926 m. 143, 1211 m. 44).
TAM_MULGA=re.compile(r'\(\s*Mülga\s*:\s*\d{1,2}\s*[./]\s*\d{1,2}\s*[./]\s*\d{4}\s*[-–]\s*[\w/ .\-–]*?md\.?(?:\s*;\s*Aynen\s+kabul\s*:[^();]*?md\.?)?\s*\)\s*',re.I)
def tam_mulga_on_not(b):
    """Madde "(Mülga: g/a/y - K/m md.)" notuyla başlıyorsa ve ardından yeniden düzenleme/değişiklik notu ya da (1) fıkrası
    yoksa, kalan metin yalnızca sonraki maddenin kenar başlığıdır: madde tamamen mülgadır. (Metin "\xa0" ile kesilmediğinde
    kenar başlığı gövdede kalır ve uzunluk ölçütü bu maddeleri kaçırır: 4628 m. 3, 2690 m. 7, 4501 m. 5...)"""
    m=TAM_MULGA.match(b)
    if not m: return False
    kalan=b[m.end():]
    if re.match(r'\s*\([^)]*(?:Yeniden|Değişik|Ek\b|Başlığı|Başlık)[^)]*\)',kalan,re.I): return False
    if re.match(r'\s*\(\s*\d+\s*\)',kalan): return False
    return True
def isrep(body):
    b=clean(body).strip()
    if not re.search(r'\(?\s*(Mülga|İptal)',b[:60],re.I): return False
    r=NOTE.sub('',b); r=re.sub(r'\[\d+\]|\(\d+\)|[\s:]','',r)
    return len(r)<25 or tam_mulga_on_not(b)
def anayasa_govde(v):
    """2709: başlık ile metin arasında "\xa0" vardır ve maddeler yalnızca "\xa0" içeren satırlarla ayrılır; genel clean()
    ilk "\xa0"'da kestiği için gövdeyi boş bırakırdı. Gövde: baştaki boşluklardan sonra ilk "\xa0"-yalnız satıra kadar."""
    v=v.lstrip('\xa0 \t\r\n')
    return re.split(r'\n[ \t\r]*\xa0[\s\xa0]*\n',v,maxsplit=1)[0]
def strip_notes(t):
    return NOTE.sub(' ',t)
def load(n):
    a=parse(n)
    if n=='2709':
        return {k:(anayasa_govde(v),isrep(anayasa_govde(v))) for k,v in a.items()}
    return {k:(clean(v),isrep(v)) for k,v in a.items()}
AYM_SONRASI=re.compile(r"(?:['’]\w*)?\s+(?:Mahkeme|Düzen|Değişik|Komisyon)",re.I)
def son_anayasa(pre):
    """Cümle önündeki son geçerli "Anayasa" anmasının konumu (yoksa -1). "Anayasa Mahkemesi", "Anayasa Düzeni",
    "Anayasa Değişiklikleri" anayasanın kendisi değildir."""
    son=-1
    for m in re.finditer(r"[Aa]nayasa\w*",pre):
        if AYM_SONRASI.match(pre[m.end():m.end()+30]): continue
        son=m.start()
    return son
def scan(corpus):
    out=[]
    for n,arts in corpus.items():
        for key,(body,rep) in arts.items():
            if rep: continue
            tx=re.sub(r'\s+',' ',strip_notes(body))
            for m in REF.finditer(tx):
                pre=tx[max(0,m.start()-160):m.start()]
                pre=re.split(r'[.;:]\s+(?=[A-ZÇĞİÖŞÜ(])',pre)[-1]
                law=None;how='internal'
                lm=list(LAWNO.finditer(pre))
                ia=son_anayasa(pre)
                if lm and not ia>lm[-1].start(): law=lm[-1].group(1);how='sayılı'
                else:
                    best=None
                    for nm,no in NAMES.items():
                        i=pre.rfind(nm)
                        if i>=0 and (best is None or i>best[0]): best=(i,no)
                    if ia>=0 and (best is None or ia>best[0]): best=(ia,'2709')
                    if best: law=best[1];how='ad'
                if re.search(r'\bbu\s+Kanun',pre[-40:],re.I) and not lm: law=n;how='bu'
                if law is None: law=n
                nums=re.findall(r"(\d{1,4})(?:/([A-Z]))?",m.group(1))
                nums=[a+('/'+b if b else '') for a,b in nums]
                gk=re.search(r'(?i)\b(geçici|ek)\s*$',pre) if law=='2709' else None
                if gk: nums=[('GEÇICI ' if gk.group(1).lower().startswith('ge') else 'EK ')+x for x in nums]  # Anayasanın geçici maddeleri
                if ' ila ' in m.group(1) or re.search(r'\d\s*-\s*\d',m.group(1)): nums=[nums[0],nums[-1]]
                ctx=tx[max(0,m.start()-110):m.end()+60]
                out.append(dict(src_law=n,src_art=key,target_law=law,how=how,nums=nums,ctx=ctx))
    return out
if __name__=='__main__':
    corpus={os.path.basename(f)[:-4]:load(os.path.basename(f)[:-4]) for f in glob.glob('txt/*.txt') if os.path.getsize(f)>3000}
    refs=scan(corpus)
    cand=[]
    for r in refs:
        L=r['target_law']
        if L in MULGA_LAW: cand.append({**r,'kind':'mülga kanuna atıf'});continue
        if L in corpus:
            for x in r['nums']:
                base=x
                if x not in corpus[L]:
                    cand.append({**r,'kind':'hedef madde yok','num':x})
                elif corpus[L][x][1]:
                    cand.append({**r,'kind':'hedef mülga','num':x})
    json.dump(cand,open('cand.json','w'),ensure_ascii=False,indent=1)
    print(len(refs),len(cand))
    from collections import Counter
    print(Counter((c['src_law'],c['kind']) for c in cand))
