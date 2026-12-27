import { katla, MADDE_NUMARASI, MADDE_ONEKI, maddeAnahtari } from './arama'
import { maddeEtiketiCumle } from './bicim'

export interface Cbk {
  no: string
  ad: string
  tarih: string | null
  sayi: string | null
  url: string
  adet: number
  ilgili: number
  /** Lean ile doğrulanmış atıf sayısı; eski veri paketinde yoktur (0 sayılır). */
  teorem?: number
}

/** Lean kanıtının hedefi (cbk/<no>.json.gz teoremler kaydındaki isteğe bağlı alanlar). */
export interface CbkHedef {
  hedef_tur?: string
  hedef_no?: string
  hedef_madde?: string | null
}

export function cbkYolu(no: string, madde?: string | null) {
  return '/cbk/' + no + (madde ? '/m/' + encodeURIComponent(madde) : '')
}

const GIRDI = new RegExp(`^\\s*(?:m\\.?\\s*|madde\\s+)?((?:${MADDE_ONEKI})\\s+(?:m\\.?\\s*|madde\\s+)?)?(${MADDE_NUMARASI})(\\s*\\/\\s*\\d+)?\\s*$`, 'i')

/**
 * "Maddeye git" girdisini çözer; kanun ve kararname sayfaları ortak kullanır.
 * '5', '14/A', 'ek 3', 'geçici 2', 'mükerrer 298' -> { anahtar }; fıkra girilirse ('5/2') -> { fikra: anahtar }; geçersizse null.
 */
export function maddeGirdisiCoz(girdi: string): { anahtar: string } | { fikra: string } | null {
  const m = GIRDI.exec(girdi)
  if (!m) return null
  const anahtar = maddeAnahtari(m[1], m[2])
  return m[3] ? { fikra: anahtar } : { anahtar }
}

/** Kanıt hedefinin sitedeki yolu; KHK (sitede metni yok) ve bilinmeyen tür için null. */
export function hedefYolu(t: CbkHedef): string | null {
  if (!t.hedef_no) return null
  if (t.hedef_tur === 'kanun') {
    return `/kanun/${t.hedef_no}` + (t.hedef_madde ? `/m/${encodeURIComponent(t.hedef_madde)}` : '')
  }
  if (t.hedef_tur === 'cbk') return cbkYolu(t.hedef_no, t.hedef_madde)
  return null
}

const HEDEF_BASI: Record<string, (no: string) => string> = {
  kanun: (no) => `${no} sayılı Kanun`,
  khk: (no) => `${no} sayılı KHK`,
  cbk: (no) => `CBK ${no}`,
}

/** Kanıt hedefinin okunur adı: '5018 sayılı Kanun m. 12', '375 sayılı KHK ek m. 33', 'CBK 2 m. 4'. */
export function hedefEtiketi(t: CbkHedef): string | null {
  const bas = t.hedef_tur && t.hedef_no ? HEDEF_BASI[t.hedef_tur]?.(t.hedef_no) : undefined
  if (!bas) return null
  return t.hedef_madde ? `${bas} ${maddeEtiketiCumle(t.hedef_madde)}` : bas
}

const CBK_MADDE = new RegExp(`^(\\d+)(?:\\s+(?:(?:m|madde)\\.?\\s*)?(?:(${MADDE_ONEKI})\\s*(?:(?:m|madde)\\.?\\s*)?)?(${MADDE_NUMARASI}))?$`, 'i')

export function cbkAra(q: string, liste: Cbk[]) {
  const ham = q.trim()
  const s = ham.replace(/^cbk\s*[-:]?\s*/i, '')
  // "cbk" öneki yazılmadıysa dört haneli yıl Resmî Gazete tarihini, beş haneli sayı RG sayısını da arar.
  const onekli = s !== ham
  const yil = !onekli && /^(19|20)\d{2}$/.test(s)
  const rgSayi = !onekli && /^\d{5}$/.test(s)
  const m = yil || rgSayi ? null : CBK_MADDE.exec(s)
  const madde = m?.[3] ? maddeAnahtari(m[2], m[3]) : null
  const kelimeler = s.split(/\s+/).map(katla)
  const uyar = (x: Cbk) =>
    yil ? x.no === s || Boolean(x.tarih?.startsWith(s))
    : rgSayi ? x.no === s || x.sayi === s
    : m ? x.no === m[1]
    : kelimeler.every(k => katla(x.ad).includes(k))
  return liste.filter(uyar).map(x => ({ ...x, madde, yol: cbkYolu(x.no, madde) }))
}

/** cbk/basliklar.json içinde madde başlığı arar ([no, madde, başlık] üçlüleri); en çok 20 sonuç. */
export function cbkBaslikAra(q: string, basliklar: [string, string, string][]) {
  const kelimeler = q.trim().split(/\s+/).filter(Boolean).map(katla)
  const sonuc: { no: string; madde: string; baslik: string; yol: string }[] = []
  if (kelimeler.length === 0) return sonuc
  for (const [no, madde, baslik] of basliklar) {
    const k = katla(baslik)
    if (!kelimeler.every((w) => k.includes(w))) continue
    sonuc.push({ no, madde, baslik, yol: cbkYolu(no, madde) })
    if (sonuc.length >= 20) break
  }
  return sonuc
}
