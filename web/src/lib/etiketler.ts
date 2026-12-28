// Verideki iç kodların (snake_case alanlar, sınıf adları, kural kimlikleri) düz Türkçe karşılıkları.
// Bütün sayfalar bu sözlüğü kullanır; yeni kod eklendiğinde yalnız buraya eklenir.
// Karşılıklar betiklerdeki tanımlardan alınmıştır (scripts/denetim_motoru.py, scripts/genis_tarama.py,
// scripts/tarama_v2.py, scripts/kaynak_indir.py); bilinmeyen kod olduğu gibi, alt çizgisiz yazılır.

import { kanunEtiketi, maddeEtiketi, tarihBicim } from './bicim'

export type Sozluk = Record<string, string>

/** Sözlükte varsa karşılığı, yoksa kodun alt çizgisiz biçimini döndürür; boş değer için `bos`. */
export function etiket(sozluk: Sozluk, kod: string | null | undefined, bos = 'bilinmiyor'): string {
  if (kod === null || kod === undefined || kod === '') return bos
  return sozluk[kod] ?? kod.replace(/_/g, ' ')
}

/** Bir kod listesini sözlükle çevirip virgülle birleştirir; liste boşsa null (çağıran göstermez). */
export function etiketListesi(sozluk: Sozluk, kodlar: unknown): string | null {
  if (!Array.isArray(kodlar) || kodlar.length === 0) return null
  return kodlar.map((k) => etiket(sozluk, String(k))).join(', ')
}

// ---------------------------------------------------------------- kesinlik ve denetim

/** Bir cevabın ya da kategorinin neye dayandığı. */
export const KESINLIK: Sozluk = {
  model_okumasi: 'yapay zekâ (dil modeli) okuması',
  veriden: 'metinden kodla doğrulandı',
  kural: 'otomatik kural',
  insan_incelemesi: 'hukukçu incelemesi',
  bilinmiyor: 'bilinmiyor',
}

export const DENETIM_DURUM: Sozluk = {
  var: 'var (veriden)',
  aday: 'aday (insan doğrulaması gerekir)',
  yok: 'yok',
  isaret_bulunmadi: 'işaret bulunmadı (yokluk kanıtlanmadı)',
  tespit_edilemedi: 'tespit edilemedi (veri yetersiz)',
}

export const SORU_AD: Sozluk = {
  s1_atif_tarihinde_hedef: 'Atıf yapıldığı tarihte hedef mevcut muydu?',
  s2_kaldirma: 'Hedef ne zaman, hangi işlemle kaldırıldı?',
  s3_kaldirma_iptali: 'Kaldırma işlemi sonradan iptal edildi mi?',
  s4_iptal_yururluk: 'İptal kararının yürürlük tarihi nedir?',
  s5_yollama: 'Genel ya da özel yollama hükmü var mı?',
  s6_karsilik_hukum: 'Yeni karşılık hüküm belirlenebiliyor mu?',
  s7_tarihsel_gecis: 'Atıf tarihsel ya da geçiş hükmü niteliğinde mi?',
  s8_uygulama_belirsizligi: 'Güncel uygulamada belirsizlik ihtimali nedir?',
}

/** İnceleme önceliği kuralları (scripts/denetim_motoru.py ONCELIK_KURALLARI). */
export const ONCELIK_KURAL: Sozluk = {
  O0: 'Hukukçu incelemesi kaydı yanlış alarm diyor',
  O1: 'Projenin kararı belirsiz ya da kaldırma sonradan iptal edilmiş olabilir',
  O2: 'Atfı yapan hüküm geçici madde ya da gerekçe geçiş niteliğine değiniyor',
  O3: 'Yollama hükmü tespit edilemedi ve atıf cümlesinde suç, ceza ya da yaptırım ifadesi var (ya da hedef bir temel ceza kanunu)',
  O4: 'Yollama hükmü tespit edilemedi',
  O5: 'Yollama hükmü var, ancak karşılık hüküm belirlenemedi ya da yollama birden çok aşamalı olabilir',
  O6: 'Yollama hükmü var',
  O7: 'Yollama hükmünü hukukçu incelemesi buldu; taramada tespit edilememişti',
}

// ---------------------------------------------------------------- okumalar

/** Yapay zekâ (dil modeli) okumasının kararı. */
export const YZ_KARAR: Sozluk = {
  gercek_yollamali: 'Sorunlu atıf; genel yollama hükmü var',
  gercek_yollamasiz: 'Sorunlu atıf; yollama hükmü tespit edilemedi',
  sahte: 'Gerçek sorun değil (yanlış alarm)',
  belirsiz: 'Belirsiz',
}

/** İlk elle derlenen listedeki (hat öncesi) kaydın durumu. */
export const HAT_ONCESI_DURUM: Sozluk = {
  bulgu: 'İlk elle derlenen listede bulgu',
  belirsiz: 'İlk elle derlenen listede belirsiz',
}

/** Anayasa Mahkemesi iptal okuması (results/aym_iptal_okuma.json). */
export const AYM_KARAR: Sozluk = {
  kapsam_disi: 'İptal kararı bu hükme ilişkin değil',
  belirsiz: 'Belirsiz: iptalin bu hükmü etkileyip etkilemediği metinden anlaşılamadı',
}

/** Kaldıran düzenlemelerin yollama bakımından taranması (results/yollama_taramasi.json). */
export const YOLLAMA_TARAMASI: Sozluk = {
  okundu_atif_yok: 'Kaldıran metin okundu; bu atfı karşılayan bir cümle bulunamadı (bu, yollama hükmü olmadığını kanıtlamaz)',
  okundu_atif_var: 'Kaldıran metinde atıf cümlesi bulundu, ancak bu atfı karşılamadığı okundu',
  aym_iptali: 'Hedef Anayasa Mahkemesi iptaliyle düştü; okunacak kaldıran metin yok',
}

export const KALDIRMA_TURU: Sozluk = { mulga: 'mülga', iptal: 'iptal' }

type InsanDurumu = { durum: string; gorus_ayriligi?: boolean | null }

/** Tarama yollama bulamadı ama hukukçu incelemesinin son durumu "Yollama bulundu" mu? Görüş ayrılığı varsa sayılmaz (öncelik kuralı O7 ile aynı). */
export function hukukcuYollamaBuldu(v: boolean | null | undefined, insan?: InsanDurumu | null): boolean {
  return v !== true && insan?.durum === 'Yollama bulundu' && !insan.gorus_ayriligi
}

/** Genel yollama bilgisi: "tespit edilemedi" ile "yok" ayrımı korunur. */
export function yollamaDurumu(v: boolean | null | undefined, insan?: InsanDurumu | null): string {
  if (v === true) return 'var'
  if (hukukcuYollamaBuldu(v, insan)) return 'hukukçu incelemesi buldu (taramada tespit edilemedi)'
  if (v === false) return 'tespit edilemedi'
  return 'belirsiz'
}

/** Zaman çizelgesi olay metnindeki "(mulga)" gibi iç kodları düzeltir. */
export function olayYazi(olay: string): string {
  return olay.replace(/\((mulga|iptal)\)/g, (_, k: string) => `(${KALDIRMA_TURU[k] ?? k})`)
}

/** Lean sonuç kodları. */
export const LEAN_SONUC: Sozluk = {
  kanunMulga: 'kanun bütünüyle mülga',
  maddeMulga: 'madde mülga',
  maddeYok: 'madde metinde yok',
}

/** Serbest metin içindeki alan adlarını ve kodları okunur karşılıklarıyla değiştirir (denetim dayanakları için). */
export function kodlariCevir(metin: string | null | undefined): string {
  if (!metin) return ''
  return metin
    .replace(/mulga_eden ve alinti_mulga alanları/g, 'kaldıran düzenleme ve mülgalık notu alanları')
    .replace(/\bmulga_eden\b/g, 'kaldıran düzenleme')
    .replace(/\balinti_mulga\b/g, 'mülgalık notu')
    .replace(/Öncelik kuralı: (O\d)\b/g, (_, k: string) => `Öncelik kuralı: ${ONCELIK_KURAL[k] ?? k}`)
    .replace(/\b(kanunMulga|maddeMulga|maddeYok)\b/g, (k) => LEAN_SONUC[k] ?? k)
    .replace(/\b(kapsam_disi|gercek_yollamali|gercek_yollamasiz)\b/g, (k) => AYM_KARAR[k] ?? YZ_KARAR[k] ?? k)
}

// ---------------------------------------------------------------- belge türleri (ek katmanlar)

export const BELGE_TURU: Sozluk = {
  KANUN: 'Kanun',
  KHK: 'Kanun hükmünde kararname',
  CB_KARARNAME: 'Cumhurbaşkanlığı kararnamesi',
  CB_YONETMELIK: 'Cumhurbaşkanlığı yönetmeliği',
  YONETMELIK: 'Bakanlar Kurulu yönetmeliği',
  TUZUK: 'Tüzük',
  KKY: 'Kurum ve kuruluş yönetmeliği',
  kanun: 'Kanun',
  khk: 'KHK',
  cb_kararname: 'CB kararnamesi',
  cb_yonetmelik: 'CB yönetmeliği',
  yonetmelik: 'Yönetmelik',
  tuzuk: 'Tüzük',
  kky: 'Kurum yönetmeliği',
  anayasa: 'Anayasa',
}

/** Geniş tarama aday etiketleri (scripts/tarama_v2.py ve scripts/genis_tarama.py). */
export const GENIS_ETIKET: Sozluk = {
  ayni_belge: 'aynı belge içinde atıf',
  ayni_kanun: 'aynı kanun içinde atıf',
  gecici_ek_kaynak: 'atfı yapan ek ya da geçici madde',
  bilincli_mulga_ifadesi: 'metin hedefi bilerek “mülga” diye anıyor',
  numara_cakismasi: 'aynı numaralı başka düzenleme var',
  degistiren_kanun: 'atfı yapan bir değiştirme düzenlemesi',
  uygulama_kanunu: 'atfı yapan bir uygulama düzenlemesi',
  degisiklik_kaydi: 'cümlede değişiklik kaydı var',
  yururluk_baglami: 'yürürlük ya da yürütme maddesi bağlamı',
  harfli_bent_olabilir: 'hedef harfli bir bent olabilir',
  adla_cozum_eski_kanun_olabilir: 'adla bulunan hedef eski kanun olabilir',
  yedek_ayristirma: 'madde başlıkları yedek yöntemle ayrıştırıldı',
  'ayni_belge + hedef madde yok': 'aynı belge içinde var olmayan maddeye atıf',
}

export const IKI_OKUMA_UYUMU: Sozluk = {
  uyusuyor: 'uyuşuyor',
  gorus_ayriligi: 'görüş ayrılığı',
  ikinci_okuma_yok: 'yapılmadı',
}

// ---------------------------------------------------------------- bulgu sayfası "Kısaca" kutusu


export interface KisacaGirdi {
  kume: string
  kaynak: { no: string | null; ad: string | null; madde: string | null }
  hedef: { no: string | null; ad: string | null; madde_gosterim: string | null }
  tur: string
  sonuc: string | null
  hukuk_hedef_durumu?: string | null
  mulga_notu_yeri?: 'metin' | 'kaldiran' | null
  mulga_eden: string | null
  kaldirma?: { kaldiran_duzenleme?: string | null; kaldirma_turu?: string | null; kaldirma_tarihi?: string | null } | null
  zaman_cizelgesi: { tarih: string; rol: string }[]
  yollama_var: boolean | null
  yollama: { hukum: string | null; alinti?: string | null } | null
  oncelik: string | null
  denetim: { oncelik: { kural?: string } | null; sorular: { anahtar: string; cevap: string | null }[] } | null
  insan_dogrulama: InsanDurumu
}

function ilkHarfKucuk(s: string): string {
  return s.charAt(0).toLocaleLowerCase('tr') + s.slice(1)
}

/** Hedefin durumunu kayıttaki alanlardan sınıflandırır; tahmin yapmaz, eşleşme yoksa null. */
export function hedefDurumu(k: Pick<KisacaGirdi, 'tur' | 'sonuc' | 'hukuk_hedef_durumu' | 'mulga_notu_yeri' | 'kaldirma'>): 'iptal' | 'kanun_mulga' | 'yok' | 'madde_mulga' | null {
  const tur = k.tur.toLocaleLowerCase('tr')
  if (k.kaldirma?.kaldirma_turu === 'iptal' || k.hukuk_hedef_durumu === 'iptal' || tur.includes('iptal')) return 'iptal'
  // Lean sonucu tarama türüne üstündür ("hedef madde yok" adayı aralık başlığıyla mülga bulunabilir: 506 m. 140).
  if (k.sonuc === 'kanunMulga') return 'kanun_mulga'
  if (k.sonuc === 'maddeYok') return 'yok'
  // Taramanın düz numara diye arayıp bulamadığı ek/geçici madde: hedef var ve mülga (506 ek m. 24).
  if (k.sonuc === 'maddeMulga' || k.mulga_notu_yeri) return 'madde_mulga'
  if (tur.includes('mülga kanun')) return 'kanun_mulga'
  if (k.hukuk_hedef_durumu === 'yok' || tur.includes('madde yok')) return 'yok'
  if (k.hukuk_hedef_durumu === 'mulga' || tur.includes('mülga')) return 'madde_mulga'
  return null
}

const DURUM_CUMLESI: Record<string, string> = {
  iptal: 'Kayda göre atıf yapılan hüküm Anayasa Mahkemesince iptal edilmiştir.',
  kanun_mulga: 'Kayda göre atıf yapılan kanun bütünüyle yürürlükten kaldırılmıştır (mülga).',
  yok: 'Atıf yapılan madde, hedef kanunun ayrıştırılmış metninde bulunamadı.',
  madde_mulga: 'Kanun metnindeki nota göre atıf yapılan madde yürürlükten kaldırılmıştır (mülga).',
}

/**
 * Bulgu sayfasının başındaki kısa açıklama. Yalnız kayıttaki alanlardan üretilir; olmayan bilgi eklenmez.
 * Dönen `yollamali`: kayıtta yollama hükmü var mı, ya da hukukçu incelemesi buldu mu (kutunun rengi buna göre nötr olur).
 */
export function bulguKisaca(k: KisacaGirdi): { cumleler: string[]; yollamali: boolean } {
  const c: string[] = []
  const kaynak = `${k.kaynak.no ? kanunEtiketi({ no: k.kaynak.no, ad: k.kaynak.ad }) : 'Bir yönetmelik'}${k.kaynak.madde ? ` ${maddeEtiketi(k.kaynak.madde)}` : ''}`
  const hedef = kanunEtiketi({ no: k.hedef.no, ad: k.hedef.ad })
  c.push(
    k.hedef.madde_gosterim
      ? `${kaynak}, ${hedef} m. ${k.hedef.madde_gosterim} hükmüne atıf yapıyor.`
      : `${kaynak}, madde belirtmeden ${hedef} metnine atıf yapıyor.`,
  )

  const durum = hedefDurumu(k)
  // Eski model ek/geçici/harfli maddeyi tanımadığı için "bulunamadı" der; genişletilmiş model aynı maddeyi mülga
  // buluyorsa iki sonuç birlikte yazılır (hangisinin doğru olduğu burada seçilmez).
  let ikinci = k.mulga_notu_yeri === 'kaldiran'
    ? 'Kaldıran hükme göre atıf yapılan madde yürürlükten kaldırılmıştır (mülga); hedef kanunun birleştirilmiş metnine bu maddenin mülga notu işlenmemiştir.'
    : !k.mulga_notu_yeri && (k.sonuc === 'maddeYok' || (!k.sonuc && k.tur.toLocaleLowerCase('tr').includes('madde yok'))) && k.hukuk_hedef_durumu === 'mulga'
      ? 'Taramada atıf yapılan madde, hedef kanunun ayrıştırılmış metninde bulunamadı; ek, geçici, mükerrer ve harfli maddeleri de tanıyan genişletilmiş modele göre ise madde yürürlükten kaldırılmıştır (mülga).'
      : durum
        ? DURUM_CUMLESI[durum]
        : ''
  const kaldiran = k.mulga_eden ?? k.kaldirma?.kaldiran_duzenleme ?? null
  if (kaldiran) {
    const t = k.kaldirma?.kaldirma_tarihi
    const zt = t ? null : k.zaman_cizelgesi.find((o) => o.rol === 'ilga')?.tarih
    const tarih = t
      ? ` (nottaki tarih ${tarihBicim(t)}; bu tarih yürürlük tarihi olmayabilir)`
      : zt
        ? ` (zaman çizelgesindeki tarih ${tarihBicim(zt)})`
        : ''
    ikinci += `${ikinci ? ' ' : ''}Kaldıran düzenleme: ${kaldiran}${tarih}.`
  }
  if (ikinci) c.push(ikinci)

  const hukukcuBuldu = hukukcuYollamaBuldu(k.yollama_var, k.insan_dogrulama)
  const okuma = k.kume === 'tarama' ? 'yapay zekâ (dil modeli) okumasına' : 'ilk elle derlenen listeye'
  if (k.yollama_var === true) {
    const hukum = k.yollama?.hukum
    let y = `Kayıtta bu atfı karşılayabilecek bir yollama hükmü var${hukum ? `: ${hukum}` : ''}. Yollamanın bu atfı gerçekten karşıladığı bilgisi ${okuma} dayanır.`
    const s6 = k.denetim?.sorular.find((q) => q.anahtar === 's6_karsilik_hukum')?.cevap
    if (s6) y += /^bilinmiyor/i.test(s6) ? ' Yeni karşılık hüküm araştırılmadı.' : ` Yeni karşılık hüküm: “${s6}”`
    c.push(y)
  } else if (hukukcuBuldu) {
    c.push(
      'Otomatik taramada bu atfı karşılayan bir yollama hükmü tespit edilemedi; hukukçu incelemesi bir yollama hükmü buldu. Gerekçesi aşağıda, “Yollama hükmü” bölümündedir.',
    )
  } else if (k.yollama_var === false) {
    c.push('Bu atfı karşılayan bir yollama hükmü tespit edilemedi; bu, böyle bir hükmün bulunmadığı anlamına gelmez.')
  } else if (k.kume !== 'tarama' && k.yollama?.alinti) {
    // Hat öncesi kayıtta otomatik yollama bilgisi yok, ama ilk elle derlenen listede bir yollama notu var.
    c.push(
      `Otomatik yollama taramasında bu kayıt için bilgi yok. İlk elle derlenen listede şu yollama notu var: “${k.yollama.alinti.trim()}”`,
    )
  } else {
    c.push('Yollama hükmü olup olmadığı bu kayıtta belirlenemedi.')
  }

  if (k.oncelik) {
    const kural = k.denetim?.oncelik?.kural
    const neden = kural && ONCELIK_KURAL[kural] ? ` (${ilkHarfKucuk(ONCELIK_KURAL[kural])})` : ''
    c.push(`İnceleme önceliği: ${ilkHarfKucuk(k.oncelik)}${neden}.`)
  }

  c.push(
    k.insan_dogrulama.durum === 'incelenmedi'
      ? 'Bu kayıt bir hukukçu tarafından incelenmedi; bu kutu kayıttaki verilerden otomatik olarak oluşturuldu.'
      : `Hukukçu incelemesi: ${k.insan_dogrulama.durum}. Bu kutu kayıttaki verilerden otomatik olarak oluşturuldu.`,
  )
  return { cumleler: c, yollamali: k.yollama_var === true || hukukcuBuldu }
}

export const YONETMELIK_HEDEF: Sozluk = {
  yururlukte: 'Yürürlükte',
  cozulemeyen: 'Hedef çözülemedi',
  kaldirilmis_madde: 'Kaldırılmış madde',
  mulga_belge: 'Mülga düzenleme',
  degismis_madde_no: 'Madde numarası değişmiş olabilir',
  madde_yok: 'Madde metinde bulunamadı',
}
