// Testlerde kullanılan küçük, elle yazılmış örnek veri. Gerçek sayı değildir; yalnız biçim sınaması içindir.
export const kanunlar = [
  { id: '657', no: '657', tertip: '5', ad: 'DEVLET MEMURLARI KANUNU', durum: 'yururlukte', alan: 'idare', kisaltma: ['DMK'], giden: 1, gelen: 2, gs: 0, ks: 0, ks_kayit: 1, kh_kayit: 0, metin: true, madde_sayisi: 2 },
  { id: '657t3', no: '657', tertip: '3', ad: 'ESKİ BİR KANUN', durum: 'yururlukte', alan: 'diger', kisaltma: [], giden: 0, gelen: 0, gs: 0, ks: 0, ks_kayit: 0, kh_kayit: 0, metin: false, madde_sayisi: null },
  { id: '6098', no: '6098', tertip: '5', ad: 'TÜRK BORÇLAR KANUNU', durum: 'yururlukte', alan: 'medeni', kisaltma: ['TBK'], giden: 0, gelen: 0, gs: 0, ks: 0, ks_kayit: 0, kh_kayit: 0, metin: true, madde_sayisi: 1 },
  { id: '765', no: '765', tertip: null, ad: 'TÜRK CEZA KANUNU', durum: 'mulga', alan: 'ceza', kisaltma: [], giden: 0, gelen: 0, gs: 0, ks: 0, ks_kayit: 0, kh_kayit: 0, metin: false, madde_sayisi: null },
]

export function meta(ust: Record<string, unknown> = {}) {
  return {
    proje: 'MevzuatLean',
    alt_baslik: 'Türk Mevzuatı Atıf ve Yürürlük Denetimi',
    uretim_zamani: '2026-12-12T20:00:00+03:00',
    commit: 'abcdef0123456789',
    commit_tarihi: null,
    dal: 'test',
    kulliyat_tarihi: '10-11 Aralık 2026',
    kulliyat_ozeti: null,
    github: 'https://github.com/hasanimer/mevzuatlean',
    sayaclar: {
      taranan_duzenleme: { deger: 3, tanim: 't', kaynak: 'k' },
      incelenen_atif: { deger: null, tanim: 't', kaynak: 'k' },
      sorunlu_aday: { deger: 2, tanim: 't', kaynak: 'k' },
      yollamasiz: { deger: 1, tanim: 't', kaynak: 'k' },
      lean_onerme: { deger: 1, tanim: 't', kaynak: 'k' },
      insan_incelemesi: { deger: 0, tanim: 't', kaynak: 'k' },
    },
    dagilim: { alan: [{ anahtar: 'idare', ad: 'İdare', sayi: 2 }], sorun_turu: [{ ad: 'Mülga maddeye atıf', sayi: 2 }], lean_sonucu: [], kanun_alani: [] },
    alanlar: [],
    alan_yontemi: 'Otomatik.',
    kisaltmalar: {},
    ag_ozeti: { dugum: 2, kenar: 1, cikarilan_atif: 5, kanunlar_arasi_atif: 1, kanun_ici_atif: 4, atif_bicimi: {} },
    kaynak_durumu: { degisiklik: { durum: 'henuz_uretilmedi', aciklama: 'results/degisiklik/son.json' } },
    son_degisiklikler: null,
    genis_kapsam: null,
    kaynak_kaydi: null,
    karar_dagilimi: { sahte: 1 },
    okunan_aday: 3,
    ham_aday: null,
    surumler: [{ karma: 'abc1234', tarih: '2026-12-12T10:00:00+03:00', ileti: 'Deneme' }],
    metin_politikasi: 'bulgulu',
    metin_kanun_sayisi: 1,
    indirmeler: [],
    veri_sozlugu: { kimlik: 'Kayıt kimliği.' },
    ...ust,
  }
}

export const kayitlar = [
  {
    kimlik: 'ML-A1', kume: 'tarama', kaynak: { id: '657', no: '657', ad: 'DEVLET MEMURLARI KANUNU', madde: '210' },
    hedef: { id: '657', no: '657', ad: 'DEVLET MEMURLARI KANUNU', madde: '209', maddeler: ['209'] }, tur: 'hedef mülga', tur_ad: 'Mülga maddeye atıf',
    sonuc: 'maddeMulga', yollama_var: false, yz_karar: 'gercek_yollamasiz', hat_oncesi_durum: null, oncelik: null, teorem_sayisi: 1, insan: 'incelenmedi', alan: 'idare', denetim_kategori: null,
  },
]

export const kayitAyrinti = {
  kimlik: 'ML-A1', kume: 'tarama', aday_id: 1,
  kaynak: { id: '657', no: '657', tertip: '5', ad: 'DEVLET MEMURLARI KANUNU', alan: 'idare', madde: '210', madde_gosterim: '210', fikra: null, bent: null },
  hedef: { id: '657', no: '657', tertip: '5', ad: 'DEVLET MEMURLARI KANUNU', alan: 'idare', maddeler: ['209'], madde_gosterim: '209' },
  tur: 'hedef mülga', tur_ad: 'Mülga maddeye atıf', sonuc: 'maddeMulga', sonuc_ad: 'Hedef madde mülga', teorem_yok_nedeni: null,
  yollama_var: false, yollama: null, yollama_taramasi: null,
  alinti_atif: '209 uncu madde ile bu madde hükümleri yönetmeliğe göre uygulanır.', alinti_mulga: '(Mülga: 31/5/2006-5510/106 md.)', mulga_eden: '5510/106',
  yz_okumasi: { karar: 'gercek_yollamasiz', karar_ad: 'Sorunlu atıf; yollama hükmü tespit edilemedi', gerekce: 'Örnek gerekçe.', kaynak: 'results/dogrulama/cikti_1.json', not: 'x' },
  oncelik: null, aym: null,
  teoremler: [{ ad: 'Mevzuat.Ornek.t1', tur: 'tarama', dosya: 'MevzuatLean/Gen/Ornek.lean', satir: 7, onerme: 'sonuc t ⟨1, 20900⟩ = .maddeMulga', url: 'https://github.com/hasanimer/mevzuatlean/blob/main/MevzuatLean/Gen/Ornek.lean#L7' }],
  resmi_kaynaklar: [], ozet: 'Örnek özet.', denetim: null, birlesik: null,
  insan_dogrulama: { durum: 'incelenmedi', inceleyen: null, tarih: null, not: null, kaynak: null },
  alan: 'idare', hedef_alan: 'idare',
  kaynak_hukum: { madde: '210', baslik: 'Cenaze giderleri', metin: '209 uncu madde ile bu madde hükümleri yönetmeliğe göre uygulanır.', kisaltildi: false, kaynak: 'corpus/657.txt' },
  hedef_hukum: { madde: '209', baslik: 'Tedavi yardımı', metin: '(Mülga: 31/5/2006-5510/106 md.)', kisaltildi: false, kaynak: 'corpus/657.txt' },
  zaman_cizelgesi: [{ tarih: '2006-05-31', olay: 'Mülga: 5510/106 md.', rol: 'ilga', kaynak: 'şerh' }],
}

export const kanun657 = {
  id: '657', no: '657', tertip: '5', ad: 'DEVLET MEMURLARI KANUNU', durum: 'yururlukte', alan: 'idare', url: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=657&MevzuatTur=1&MevzuatTertip=5',
  kunye: { kabul_tarihi: '1965-07-14' }, madde_sayisi: 2, mulga_madde_sayisi: 1, metin: true, giden: 1, gelen: 2, giden_sorunlu: 0, gelen_sorunlu: 0, ic_atif: 3,
  giden_kenarlar: [['6098', 1, 0]], gelen_kenarlar: [], kayitlar_kaynak: ['ML-A1'], kayitlar_hedef: ['ML-A1'], mulga_maddeler: ['209'], aym: [], degisiklik_gecmisi: null,
  teoremler: [], yollamalar: [],
}

export const metin657 = {
  id: '657', kaynak: 'corpus/657.txt',
  maddeler: [
    { m: '209', b: 'Tedavi yardımı', p: ['(Mülga: 31/5/2006-5510/106 md.)'], mulga: true },
    { m: '210', b: 'Cenaze giderleri', p: ['Devlet memurlarının ölümü halinde cenaze giderleri kurumlarınca ödenir.'], mulga: false },
  ],
}
