"""Tüm yürürlükteki kanunları indir, atıf tara, ADAY (doğrulanmamış) listesi üret.
Kullanım: python3 scripts/tarama_tum.py [liste|indir|tara|hepsi]"""
import re,html,subprocess,sys,json,os,time,glob,shutil
from collections import Counter
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS=os.path.join(ROOT,'corpus'); os.environ['MEVZUAT_TXT']=CORPUS
sys.path.insert(0,os.path.join(ROOT,'scripts'))
SEED=os.environ.get('MEVZUAT_SEED','')  # isteğe bağlı: daha önce indirilmiş kanun metinleri klasörü
H=['-H','Content-Type: application/json','-H','AdaletApplicationName: UyapMevzuat']
def search(tur,page):
    body=json.dumps({"data":{"pageSize":20,"pageNumber":page,"mevzuatTurList":[tur],"sortFields":["RESMI_GAZETE_TARIHI"],"sortDirection":"desc"},"applicationName":"UyapMevzuat","paging":True})
    for i in range(6):
        time.sleep(0.7+i)
        r=subprocess.run(['curl','-s','-m','40','-X','POST','https://bedesten.adalet.gov.tr/mevzuat/searchDocuments',*H,'-d',body],capture_output=True)
        try:
            d=json.loads(r.stdout)['data']
            if d.get('mevzuatList'): return d
        except Exception: pass
    return None
def liste(tur,out):
    if os.path.exists(out): return json.load(open(out))
    res=[];p=1;total=None
    while total is None or len(res)<total:
        d=search(tur,p)
        if d is None: print('sayfa alınamadı',tur,p); break
        total=d['total']; res+= [dict(no=m['mevzuatNo'],tertip=m['mevzuatTertip'],ad=m['mevzuatAdi'].strip()) for m in d['mevzuatList']]; p+=1
    json.dump(res,open(out,'w'),ensure_ascii=False)
    return res
def get(n,ter,tur=1):
    url=f'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}&MevzuatNo={n}&MevzuatTertip={ter}'
    for i in range(4):
        time.sleep(0.6)
        r=subprocess.run(['curl','-sL','-m','60','-A','Mozilla/5.0',url],capture_output=True)
        t=r.stdout.decode('utf-8','ignore')
        t=html.unescape(re.sub(r'<[^>]+>',' ',re.sub(r'(?s)<(script|style).*?</\1>','',t)))
        if len(t)>1500: return t
    return ''
def indir(kanunlar):
    os.makedirs(CORPUS,exist_ok=True); fail=[]
    for k in kanunlar:
        f=os.path.join(CORPUS,f"{k['no']}.txt")
        if os.path.exists(f) and os.path.getsize(f)>1500: continue
        s=os.path.join(SEED,f"{k['no']}.txt") if SEED else ''
        if s and os.path.exists(s) and os.path.getsize(s)>3000: shutil.copy(s,f); continue
        t=get(k['no'],k['tertip'])
        if not t and k['tertip']!=5: t=get(k['no'],5)
        if t: open(f,'w').write(t)
        else: fail.append(k['no']); print('başarısız',k['no'],flush=True)
    return fail
def tara():
    import scan
    kan=json.load(open(os.path.join(ROOT,'corpus','_kanunlar.json')))
    mul=json.load(open(os.path.join(ROOT,'corpus','_mulga.json'))) if os.path.exists(os.path.join(ROOT,'corpus','_mulga.json')) else []
    cur={str(k['no']) for k in kan}
    # bütünüyle mülga kanunlar: Bedesten MULGA listesi, yürürlükte olanlar hariç
    mulno={str(m['no']) for m in mul}-cur
    scan.MULGA_LAW=set(scan.MULGA_LAW)|mulno
    corpus={}
    for k in kan:
        f=os.path.join(CORPUS,f"{k['no']}.txt")
        if os.path.exists(f) and os.path.getsize(f)>300: corpus[str(k['no'])]=scan.load(str(k['no']))
    refs=scan.scan(corpus)
    # aralıklı mülga başlıklı kanunlar: 'hedef yok' sahte sayılır
    araliklı={n for n in corpus if re.search(r'(?m)^\s*Madde\s+\d+\s*[–-]\s*\d+\s*[–-]|MADDE\s+\d+\s+ila\s+\d+\s*-',open(os.path.join(CORPUS,n+'.txt')).read())}
    degistiren={str(k['no']) for k in kan if re.search(r'DEĞİŞİKLİK YAPILMASINA|DEĞİŞTİRİLMESİNE|DAİR (?:BAZI )?KANUNLARDA|YÜRÜRLÜKTEN KALDIR|KANUN HÜKMÜNDE KARARNAME',k['ad'].upper())}
    uygulama={str(k['no']) for k in kan if re.search(r'UYGULAMA|YÜRÜRLÜK|KURULUŞ VE GÖREVLER',k['ad'].upper())}
    cand=[]
    for r in refs:
        L=r['target_law']
        if L in scan.MULGA_LAW and L not in corpus: cand.append({**r,'kind':'mülga kanuna atıf'});continue
        if L in corpus:
            for x in r['nums']:
                if x not in corpus[L]: cand.append({**r,'kind':'hedef madde yok','num':x})
                elif corpus[L][x][1]: cand.append({**r,'kind':'hedef mülga','num':x})
    toplam=len(cand); elenen=Counter(); kalan=[]
    for c in cand:
        s=c['src_art']; why=None
        if c['how']=='bu' or (c['target_law']==c['src_law'] and c['how']=='internal'): why='ayni_kanun_ici_atif'
        elif c['src_law']==c['target_law']: why='ayni_kanun_ici_atif'
        elif s.startswith(('GEÇİCİ','EK')): why='gecici_ek_madde_kaynak'
        elif re.search(r'yürürlüğe gir|yürürlük|yürüt',c['ctx'][:170],re.I) and re.search(r'yürürlüğe\s+gir|yürütür|yürürlükten',c['ctx'],re.I): why='yururluk_yurutme_baglami'
        elif re.search(r'yürürlükten\s+kald|mülga|yürürlükte\s+iken|yürürlükte\s+bulunan|yürürlüğe\s+girdiği|yerine\s+işlen|uygulanmaz|yürürlükte\s+olan|ilgili\s+olup|kaldırılan',c['ctx'],re.I): why='kasitli_mulga_gecis_baglami'
        elif re.search(r'yürürlükten\s+kaldır|yürürlükten\s+kalk|hükümleri\s+saklıdır|uygulanmaz|yürürlükte\s+iken',re.sub(r'\s+',' ',corpus[c['src_law']][s][0]),re.I): why='kaldirma_gecis_maddesi_kaynak'
        elif c['src_law'] in uygulama: why='uygulama_gecis_kanunu_kaynak'
        elif c['src_law'] in degistiren: why='degistiren_kanun_kaynak'
        elif c['kind']=='hedef madde yok' and c['target_law'] in araliklı: why='aralikli_mulga_baslik_hedef_kanun'
        elif c['kind']=='hedef madde yok' and c.get('num') and re.fullmatch(r'\d+',c['num']) and int(c['num'])>max([int(k) for k in corpus[c['target_law']] if re.fullmatch(r'\d+',k)]+[0]) and False: why=None
        if why: elenen[why]+=1
        else: kalan.append(c)
    # tekilleştir
    seen=set();u=[]
    for c in kalan:
        key=(c['src_law'],c['src_art'],c['target_law'],c.get('num'),c['kind'],c['ctx'][:80])
        if key in seen: elenen['tekrar']+=1; continue
        seen.add(key);u.append(c)
    # sıralama: mülga>mülga kanun>yok; 'sayılı' veya 'ad' ile açık atıf önce
    kr={'hedef mülga':0,'mülga kanuna atıf':1,'hedef madde yok':2}; hw={'sayılı':0,'ad':1,'internal':2,'bu':3}
    u.sort(key=lambda c:(kr[c['kind']],hw[c['how']]))
    out=[dict(kaynak_kanun=c['src_law'],kaynak_madde=c['src_art'],hedef_kanun=c['target_law'],hedef_madde=c.get('num') or c['nums'],tur=c['kind'],atif_biçimi=c['how'],baglam=c['ctx'],dogrulandi=False) for c in u]
    json.dump(dict(not_='DOĞRULANMAMIŞ ADAYLAR',indirilen_kanun=len(corpus),cikarilan_atif=len(refs),ham_aday=toplam,elenen=dict(elenen),aday=out),open(os.path.join(ROOT,'results','adaylar_tum.json'),'w'),ensure_ascii=False,indent=1)
    print(dict(kanun=len(corpus),atif=len(refs),ham=toplam,elenen=dict(elenen),kalan=len(out),tur=Counter(o['tur'] for o in out)))
if __name__=='__main__':
    a=sys.argv[1] if len(sys.argv)>1 else 'hepsi'
    os.makedirs(CORPUS,exist_ok=True)
    kan=liste('KANUN',os.path.join(CORPUS,'_kanunlar.json')); print('kanun listesi',len(kan))
    if a in('hepsi','liste'): liste('MULGA',os.path.join(CORPUS,'_mulga.json'))
    if a in('hepsi','indir'): print('başarısız',indir(kan))
    if a in('hepsi','tara'): tara()
