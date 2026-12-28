// web/public/veri altındaki dosyaların biçimi (scripts/web_veri_uret.py üretir).

export type KaynakDurumu = 'mevcut' | 'henuz_uretilmedi'

export interface Sayac {
  deger: number | null | undefined
  tanim: string
  kaynak: string
}

export interface DagilimSatiri {
  anahtar?: string
  ad: string
  sayi: number
}

export interface Surum {
  karma: string
  tarih: string
  ileti: string
}

export interface IndirmeDosyasi {
  dosya: string
  aciklama: string
  bicim: string
  bayt: number
}

export interface Meta {
  proje: string
  alt_baslik: string
  uretim_zamani: string
  commit: string | null
  commit_tarihi: string | null
  dal: string | null
  kulliyat_tarihi: string | null
  kulliyat_ozeti: string | null
  github: string
  sayaclar: Record<string, Sayac>
  dagilim: {
    alan: DagilimSatiri[]
    sorun_turu: DagilimSatiri[]
    lean_sonucu: DagilimSatiri[]
    kanun_alani: DagilimSatiri[]
  }
  alanlar: { anahtar: string; ad: string }[]
  alan_yontemi: string
  kisaltmalar: Record<string, string>
  ag_ozeti: {
    dugum: number
    kenar: number
    cikarilan_atif: number
    kanunlar_arasi_atif: number
    kanun_ici_atif: number
    atif_bicimi: Record<string, number>
  }
  kaynak_durumu: Record<string, { durum: KaynakDurumu; aciklama: string | null }>
  son_degisiklikler: DegisiklikOzeti | null
  genis_kapsam: unknown
  ek_katman?: {
    ek_okuma: { durum: KaynakDurumu; ozet: EkOkumaOzeti | null; kaynak: string; aday_sayisi: number | null; cikti_dosyasi: number | null }
    genis: { durum: KaynakDurumu; aday?: number | null; politika_sonrasi_kalan?: number | null; kaynak: string }
  }
  kaynak_kaydi: unknown
  karar_dagilimi: Record<string, number>
  okunan_aday: number
  ham_aday: number | null
  surumler: Surum[]
  metin_politikasi: string
  metin_kanun_sayisi: number
  indirmeler: IndirmeDosyasi[]
  veri_sozlugu: Record<string, string>
}

export type KanunDurumu = 'yururlukte' | 'mulga' | 'bilinmiyor'

export interface KanunOzet {
  id: string
  no: string
  tertip: string | null
  ad: string | null
  durum: KanunDurumu
  alan: string
  kisaltma: string[]
  giden: number
  gelen: number
  gs: number
  ks: number
  ks_kayit: number
  kh_kayit: number
  metin: boolean
  metin_kismi?: boolean
  madde_sayisi: number | null
}

/** [karşı kanun kimliği, atıf sayısı, sorunlu kayıt sayısı] */
export type KenarSatiri = [string, number, number]

export interface KanunAyrinti {
  id: string
  no: string
  tertip: string | null
  ad: string | null
  durum: KanunDurumu
  durum_kaynagi?: string | null
  alan: string
  url: string | null
  kunye: { kabul_tarihi?: string; rg_tarihi?: string; rg_bitis?: string; dustur?: string; rg_sayi?: string; dustur_tertip?: string }
  madde_sayisi: number | null
  mulga_madde_sayisi: number | null
  metin: boolean
  giden: number
  gelen: number
  giden_sorunlu: number
  gelen_sorunlu: number
  ic_atif: number
  giden_kenarlar: KenarSatiri[]
  gelen_kenarlar: KenarSatiri[]
  kayitlar_kaynak: string[]
  kayitlar_hedef: string[]
  mulga_maddeler: string[] | null
  aym: { kimlik: string; karar: string; hedef: string; aciklama: string | null }[]
  degisiklik_gecmisi: unknown
  metin_kismi?: boolean
  ek_okuma?: { id: string; rol: 'kaynak' | 'hedef'; karar: string }[]
}

export interface MaddeMetni {
  m: string
  b: string | null
  p: string[]
  /** Basılı metinde sayfa altında duran, işareti bu maddede geçen dipnotlar. */
  d?: string[]
  /** Hangi maddeye ait olduğu belirlenemeyen sayfa altı dipnotları. */
  d_belirsiz?: string[]
  /** Birden çok maddenin ortak başlığı, resmî metindeki yazımıyla ('7 ila 10'). */
  ortak?: string
  /** Aynı numarayı taşıyan sonraki maddeler. */
  ayni?: AyniNumarali[]
  mulga: boolean
}

export interface AyniNumarali extends Omit<MaddeMetni, 'm' | 'ayni' | 'mulga'> {
  /** Resmî metinde bu maddeden hemen önce gelen maddenin anahtarı. */
  sonra: string | null
  /** Ondan önceki, listede kendi kaydı olan son madde. */
  yer: string
  mulga?: unknown
}

export interface KanunMetni {
  id: string
  kaynak: string
  /** true: dosyada yalnız kayıtlarda geçen maddeler var (web paketi küçük tutulur). */
  kismi?: boolean
  toplam_madde?: number
  maddeler: MaddeMetni[]
}

export interface KayitOzet {
  kimlik: string
  kume: 'tarama' | 'hat_oncesi'
  kaynak: { id: string | null; no: string | null; ad: string | null; madde: string | null }
  hedef: { id: string | null; no: string | null; ad: string | null; madde: string | null; maddeler: string[] }
  tur: string
  tur_ad: string
  sonuc: string | null
  yollama_var: boolean | null
  yz_karar: string | null
  hat_oncesi_durum: string | null
  oncelik: string | null
  teorem_sayisi: number
  insan: string
  alan: string
  denetim_kategori: string | null
}

export interface Teorem {
  ad: string
  tur: string
  dosya: string | null
  satir: number | null
  onerme: string | null
  aciklama?: string | null
  url: string | null
  not?: string
}

export interface Hukum {
  madde: string
  baslik: string | null
  metin: string
  kisaltildi: boolean
  kaynak: string
  dipnotlar?: string[]
  dipnotlar_belirsiz?: string[]
}

export interface ZamanOlayi {
  tarih: string
  olay: string
  rol: string
  kaynak: string
}

export interface KayitAyrinti {
  kimlik: string
  kume: 'tarama' | 'hat_oncesi'
  aday_id?: number
  bulgu_no?: number
  kaynak: {
    id: string | null
    no: string | null
    tertip: string | null
    ad: string | null
    alan: string
    madde: string | null
    madde_gosterim: string | null
    fikra: string | null
    bent: string | null
    serbest_metin?: string
  }
  hedef: {
    id: string | null
    no: string | null
    tertip: string | null
    ad: string | null
    alan: string
    tur?: string
    maddeler: string[]
    madde_gosterim: string | null
    serbest_metin?: string
  }
  ek_ciftler?: { kaynak_no: string | null; kaynak_madde: string | null; hedef_no: string | null; hedef_madde: string | null }[]
  tur: string
  tur_ad: string
  sonuc: string | null
  sonuc_ad: string | null
  hukuk_hedef_durumu?: string | null
  hukuk_hedef_durumu_ad?: string | null
  /** Taramanın "madde yok" dediği ama mülga bulunan hedef: notu maddenin metninde mi, yalnız kaldıran hükümde mi? */
  mulga_notu_yeri?: 'metin' | 'kaldiran' | null
  teorem_yok_nedeni: string | null
  yollama_var: boolean | null
  yollama: { hukum: string | null; alinti: string | null } | null
  yollama_taramasi: {
    durum: string
    kaldiran: string[]
    okunan: string[]
    okunamayan: string[]
    cumle_sayisi: number
    cumleler: string[]
  } | null
  alinti_atif: string | null
  alinti_mulga: string | null
  mulga_eden: string | null
  yz_okumasi: { karar: string; karar_ad: string; gerekce: string | null; kaynak: string | null; not: string } | null
  hat_oncesi_durum?: string
  belirsiz_nedeni?: string | null
  oncelik: string | null
  aym: { karar: string; aciklama: string | null; kaynak: string } | null
  teoremler: Teorem[]
  teoremler_lean_dosyasi?: unknown[]
  lean_ile_kanitli?: boolean
  resmi_kaynaklar: { ad: string; url: string }[]
  ozet: string | null
  denetim: DenetimOzeti | null
  birlesik: Record<string, unknown> | null
  insan_dogrulama: {
    durum: string
    inceleyen: string | null
    tarih: string | null
    not: string | null
    kaynak: string | null
    gorus_ayriligi?: boolean
    insan_inceleme_sayisi?: number
    yz_inceleme?: { son_durum: string | null; sayi: number; not: string } | null
  }
  alan: string
  hedef_alan: string
  kaynak_hukum: Hukum | null
  hedef_hukum: Hukum | null
  zaman_cizelgesi: ZamanOlayi[]
}

export interface AgVerisi {
  aciklama: string
  dugumler: { id: string; no: string; ad: string | null; alan: string; durum: KanunDurumu; giden: number; gelen: number; sorunlu: number }[]
  bagsiz_kanun_sayisi: number
  /** Çizilmeyen kanunların durum dökümü (yururlukte / mulga / bilinmiyor). */
  bagsiz_durum?: Record<string, number>
  /** [kaynak, hedef, atıf sayısı, sorunlu kayıt sayısı] */
  kenarlar: [string, string, number, number][]
}

export interface DenetimOzeti {
  kaynak: string
  kategoriler: { anahtar: string; ad: string; durum: string; kesinlik: string | null; dayanak: string | null }[]
  sorular: { anahtar: string; cevap: string | null; dayanak: string | null; kesinlik: string | null }[]
  oncelik: { duzey?: string; kural?: string; gerekce?: string[]; sinirlilik?: string[] } | null
  alintilar_kodla_dogrulandi?: boolean | null
  insan_dogrulama?: unknown
}

export interface DegisiklikOzeti {
  not_: string | null
  kaynak: string | null
  baslangic: string | null
  bitis: string | null
  bildirilen_toplam: number | null
  alinan: number | null
  karsilastirma: {
    yeni_kanunlar: { no: string; ad?: string }[] | null
    listeden_cikanlar: { no: string; ad?: string }[] | null
    ad_degisenler: { no: string; ad?: string; eski_ad?: string; yeni_ad?: string }[] | null
    guncelleme_degisenler: unknown
    guncelleme_karsilastirmasi: string | null
    sayilar: Record<string, number | null> | null
  }
  dosya: string
}

export interface EkOkumaOzeti {
  aday: number
  okunan: number
  kabul: number
  red: number
  kaniti_tutmayan: number
  dagilim: Record<string, number>
  not_?: string
}

export interface EkOkumaKaydi {
  id: string
  kume: 'genis' | string
  sonuc: 'kabul' | 'red' | 'kaniti_tutmayan'
  karar: string
  ikinci_okuma?: { ikinci_karar: string; gerekce: string } | null
  iki_okuma_uyumu?: 'uyusuyor' | 'gorus_ayriligi' | 'ikinci_okuma_yok' | null
  karar_ad: string
  kaynak_tur: string
  kaynak_no: string | null
  kaynak_anahtar: string
  kaynak_ad: string | null
  kaynak_madde: string | null
  hedef_tur: string
  hedef_no: string | null
  hedef_ad: string | null
  hedef_madde: string | null
  tur: string
  neden: string | null
  alinti_atif: string | null
  alinti_mulga: string | null
  mulga_eden: string | null
  yollama: { hukum: string | null; alinti: string | null } | null
  kanit_sorunu: string[] | null
  yz_okumasi: true
  insan_dogrulama: string
}

export interface EkOkumaDosyasi {
  durum: KaynakDurumu
  kaynak: string
  not: string
  ozet: EkOkumaOzeti | null
  aday_sayisi: number | null
  cikti_dosyasi: number | null
  kayitlar: EkOkumaKaydi[]
}

export interface GenisAday {
  kimlik: string
  kaynak_tur: string
  kaynak_no: string | null
  kaynak_tertip: number | null
  kaynak_ad: string | null
  kaynak_madde: string | null
  hedef_tur: string | null
  hedef_no: string | null
  hedef_ad: string | null
  hedef_madde: string | null
  tur: string
  etiketler: string[]
  politika_kalan: boolean
  baglam: string | null
  dogrulama: string
  insan_dogrulama: string
}

export interface GenisDosyasi {
  durum: KaynakDurumu
  kaynak: string
  not?: string
  uretim_zamani?: string
  toplam?: number
  politika_sonrasi_kalan?: number
  politika_elenen_etiketler?: string[]
  adaylar: GenisAday[]
  ozet: unknown
}
