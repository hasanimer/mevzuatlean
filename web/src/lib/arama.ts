import { KISALTMALAR } from './kisaltmalar'
import type { KanunOzet } from './tipler'

/** Türkçe harfleri ASCII karşılığına indirir, büyük harfe çevirir, nokta ve boşlukları atar. */
export function katla(s: string): string {
  return s
    .toLocaleUpperCase('tr')
    .replace(/İ/g, 'I')
    .replace(/Ş/g, 'S')
    .replace(/Ğ/g, 'G')
    .replace(/Ü/g, 'U')
    .replace(/Ö/g, 'O')
    .replace(/Ç/g, 'C')
    .replace(/Â/g, 'A')
    .replace(/Î/g, 'I')
    .replace(/Û/g, 'U')
    .replace(/[.\s]/g, '')
}

const KISALTMA_KATLI: Map<string, { kisaltma: string; no: string }> = new Map(
  Object.entries(KISALTMALAR).map(([k, no]) => [katla(k), { kisaltma: k, no }]),
)

export type AramaSonucu =
  | { tur: 'kanun'; kanunNo: string; madde: string | null; kisaltma: string | null }
  | { tur: 'kimlik'; kimlik: string }
  | { tur: 'metin'; metin: string; madde?: string }
  | { tur: 'fikra'; oneri: string }
  | { tur: 'bos' }

/** Madde numarası girdisinin öneki ve numarası. i bayrağı 'İ'/'i' ve 'I'/'ı' çiftlerini eşlemez; büyük harfli yazım açıkça verilir. */
export const MADDE_ONEKI = '(?:ek\\s+)?(?:geçici|gecici|GEÇİCİ)|ek|mükerrer|mukerrer|mük\\.?|muvakkat'
export const MADDE_NUMARASI = '\\d{1,4}(?:\\s*\\/\\s*[a-zçğıöşüA-ZÇĞİÖŞÜ]{1,2})?'

/** Madde anahtarını veri dosyalarındaki biçime getirir: '210', '14/A', 'EK 3', 'GEÇİCİ 2', 'MÜKERRER 298', 'EK GEÇİCİ 1'. */
export function maddeAnahtari(onek: string | null | undefined, numara: string): string {
  const n = numara.replace(/\s+/g, '').toLocaleUpperCase('tr')
  const o = (onek || '').trim().toLocaleLowerCase('tr')
  if (/^ek\s+ge/.test(o)) return `EK GEÇİCİ ${n}`
  if (o.startsWith('ek')) return `EK ${n}`
  if (o.startsWith('mük') || o.startsWith('muk')) return `MÜKERRER ${n}`
  if (o.startsWith('muv')) return `MUVAKKAT ${n}`
  if (o.startsWith('geç') || o.startsWith('gec')) return `GEÇİCİ ${n}`
  return n
}

// Önek "madde" sözcüğünden önce de gelebilir: "VUK mükerrer madde 298".
const MADDE_SONU = new RegExp(
  `^(.+?)[\\s,;]+(?:(?:m|md|mad|madde|maddesi)\\.?\\s*((?:${MADDE_ONEKI})\\s+)?|((?:${MADDE_ONEKI})\\s+)(?:m|md|mad|madde)\\.?\\s*)(${MADDE_NUMARASI})\\s*\\.?$`, 'i')
const NUMARA_BAS = /^(\d{1,4})(?:\s*sayılı(?:\s+kanun\w*)?)?$/i
const SON_NUMARA = new RegExp(`^(.*?)[\\s,]+((?:${MADDE_ONEKI})\\s+)?(${MADDE_NUMARASI})$`, 'i')

function kanunBas(bas: string): { no: string; kisaltma: string | null } | null {
  const b = bas.trim()
  const n = NUMARA_BAS.exec(b)
  if (n) return { no: n[1], kisaltma: null }
  const k = KISALTMA_KATLI.get(katla(b))
  if (k) return { no: k.no, kisaltma: k.kisaltma }
  return null
}

function maddeAramasi(s: string): AramaSonucu | null {
  const isaret = MADDE_SONU.exec(s)
  const son = isaret ? [isaret[0], isaret[1], isaret[2] ?? isaret[3], isaret[4]] : SON_NUMARA.exec(s)
  if (!son) return null
  const [, bas, onek, numara] = son
  const madde = maddeAnahtari(onek, numara)
  const k = kanunBas(bas)
  if (!k) return { tur: 'metin', metin: bas, madde }
  // “657 210” gibi iki sayıyı madde araması sayma; “213 mükerrer 298” açıktır.
  if (!isaret && !k.kisaltma && !onek) return null
  return { tur: 'kanun', kanunNo: k.no, madde, kisaltma: k.kisaltma }
}

/**
 * Arama ifadesini ayrıştırır.
 * Desteklenen biçimler: '657', '657 sayılı', '657 m. 210', '657 madde 210', 'TBK 344', 'HMK m. 119', 'İİK 89',
 * 'Türk Borçlar Kanunu 344', 'DMK ek 9', 'ML-A1029'. Fıkra numarası varsa maddeye geçişi ayrı önerir.
 */
export function aramaAyristir(girdi: string): AramaSonucu {
  const s = girdi.trim().replace(/\s+/g, ' ')
  if (!s) return { tur: 'bos' }
  const kim = /^ML-?([AH])\s*(\d{1,5})$/i.exec(s)
  if (kim) return { tur: 'kimlik', kimlik: `ML-${kim[1].toUpperCase()}${kim[2]}` }

  const yalniz = kanunBas(s)
  if (yalniz) return { tur: 'kanun', kanunNo: yalniz.no, madde: null, kisaltma: yalniz.kisaltma }
  const fikra = /^(.*?)\s*\/\s*\d+\.?$/.exec(s)
  if (fikra && maddeAramasi(fikra[1])) return { tur: 'fikra', oneri: fikra[1] }
  return maddeAramasi(s) ?? { tur: 'metin', metin: s }
}

function metinKatla(s: string): string {
  return s
    .toLocaleLowerCase('tr')
    .replace(/ı/g, 'i')
    .replace(/ş/g, 's')
    .replace(/ğ/g, 'g')
    .replace(/ü/g, 'u')
    .replace(/ö/g, 'o')
    .replace(/ç/g, 'c')
    .replace(/[âà]/g, 'a')
    .replace(/[îì]/g, 'i')
    .replace(/[ûù]/g, 'u')
    .replace(/i̇/g, 'i')
    .replace(/[^a-z0-9 ]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
}

const DURUM_SIRA: Record<string, number> = { yururlukte: 0, mulga: 1, bilinmiyor: 2 }

/** Kanun listesinde arar; numara eşleşmesinde aynı numaralı bütün kanunlar (tertip ayrımıyla) döner. */
export function kanunAra(girdi: string | AramaSonucu, liste: KanunOzet[], sinir = 10): KanunOzet[] {
  const a = typeof girdi === 'string' ? aramaAyristir(girdi) : girdi
  if (a.tur === 'bos' || a.tur === 'kimlik' || a.tur === 'fikra') return []
  if (a.tur === 'kanun') {
    return liste
      .filter((k) => k.no === a.kanunNo)
      .sort((x, y) => (DURUM_SIRA[x.durum] ?? 3) - (DURUM_SIRA[y.durum] ?? 3) || Number(y.tertip ?? 0) - Number(x.tertip ?? 0))
      .slice(0, sinir)
  }
  const q = metinKatla(a.metin)
  if (!q) return []
  const sozcukler = q.split(' ')
  const puanli: { k: KanunOzet; p: number }[] = []
  for (const k of liste) {
    const ad = metinKatla(k.ad || '')
    if (a.madde && ad !== q) continue
    let p = 0
    if (k.no.startsWith(q)) p += 4
    if (ad.startsWith(q)) p += 3
    if (sozcukler.every((w) => ad.includes(w))) p += 2
    if (p === 0) continue
    if (k.durum === 'yururlukte') p += 0.5
    p += Math.min(1, (k.gelen + k.giden) / 500)
    puanli.push({ k, p })
  }
  return puanli
    .sort((x, y) => y.p - x.p)
    .slice(0, sinir)
    .map((x) => x.k)
}

/** Arama sonucu için gidilecek adres (HashRouter yolu). */
export function aramaHedefi(a: AramaSonucu, eslesen: KanunOzet[]): string | null {
  if (a.tur === 'kimlik') return `/bulgu/${a.kimlik}`
  if (a.tur !== 'kanun' && a.tur !== 'metin') return null
  const id = eslesen[0]?.id ?? (a.tur === 'kanun' ? a.kanunNo : null)
  if (!id) return null
  return a.madde ? `/kanun/${id}/m/${encodeURIComponent(a.madde)}` : `/kanun/${id}`
}
