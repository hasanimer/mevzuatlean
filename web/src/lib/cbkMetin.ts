/**
 * CBK madde metni için saf yardımcılar (React içermez).
 * Ayrıştırıcı madde paragraflarını düz dizi olarak verir; bölüm başlıkları ve kararnamenin sonundaki
 * dipnotlar da bazen son maddeye eklenir. Bu işlevler onları düzenli ifadeyle ayırır; veri değişmez.
 */

export type ParagrafTuru = 'dipnot' | 'bolum' | 'not' | 'fikra' | 'bent' | 'altbent' | 'duz'

export type Mulga = 'mulga' | 'iptal'

export interface MaddeParcalari {
  govde: string[]
  /** Maddenin sonuna eklenmiş sonraki bölüm başlığı paragrafları; yoksa null. */
  sonrakiBolum: string[] | null
  /** Maddenin sonuna eklenmiş kararname dipnotları ("[n] ..."). */
  dipnotlar: string[]
  mulga: Mulga | false
}

export interface DipnotParcasi {
  metin: string
  dipnot: boolean
}

/** Başlıktaki dipnot işaretlerini atar: 'Genel Sekreter [2]' -> 'Genel Sekreter'. Boşsa null. */
export function baslikTemiz(b: string | null | undefined): string | null {
  return b?.replace(/\s*\[\d+\]/g, '').trim() || null
}

const DIPNOT = /^\[\d+\]\s/
const BOLUM = /^[A-ZÇĞİÖŞÜ]+\s+(BÖLÜM|KISIM)(\s*\[\d+\])*$/
const NOT = /^\(\s*(Mülga|Değişik|Ek|Başlığı[^:]*|İptal)[^)]*:\s*(RG|Anayasa Mahkemesi)/
const FIKRA = /^\(\d+\)/
const BENT = /^[a-zçğıöşü]\)/
const ALTBENT = /^(\d+\)|\([a-zçğıöşü]\)|\d+\.)\s/
const MADDE_BASI = /^MADDE\s+\d/

/** Paragrafın görünüm türü. Sınamalar sırayla yapılır; ilk tutan kazanır. */
export function paragrafTuru(p: string): ParagrafTuru {
  const s = p.trim()
  if (DIPNOT.test(s)) return 'dipnot'
  if (BOLUM.test(s)) return 'bolum'
  if (NOT.test(s) && s.replace(/\s*\.$/, '').endsWith(')')) return 'not'
  if (FIKRA.test(s)) return 'fikra'
  if (BENT.test(s)) return 'bent'
  if (ALTBENT.test(s)) return 'altbent'
  return 'duz'
}

/** 'CUMHURBAŞKANLIĞI POLİTİKA KURULLARI', 'YATIRIM VE FİNANS OFİSİ [248]' gibi tamamı büyük harfli ad satırı. */
function buyukHarfliAd(p: string): boolean {
  const s = baslikTemiz(p) ?? ''
  return /[A-ZÇĞİÖŞÜ]/.test(s) && s === s.toLocaleUpperCase('tr') && !MADDE_BASI.test(s)
}

/**
 * Madde paragraflarını gövde, sonraki bölüm başlığı ve dipnotlar olarak ayırır.
 * 1) Sondaki ardışık dipnot paragrafları ayrılır.
 * 2) Kalanın yalnız son 3 paragrafında ilk bölüm başlığı aranır; o ve sonrası sonraki bölümdür. Hemen önünde
 *    bir KISIM satırı (gerekirse araya büyük harfli kısım adıyla) varsa sonraki bölüm oradan başlar. Sonraki bölümde
 *    "MADDE n" ile başlayan paragraf varsa (ayrıştırıcı sonraki maddeyi eklemiş) ayrım yapılmaz; metin kaybolmasın.
 * 3) Gövdenin tamamı değişiklik notuysa ve notlarda Mülga/İptal işareti varsa madde mülga (ya da AYM iptali) sayılır.
 */
export function maddeAyir(p: readonly string[]): MaddeParcalari {
  let son = p.length
  while (son > 0 && paragrafTuru(p[son - 1]) === 'dipnot') son--
  const dipnotlar = p.slice(son)
  const kalan = p.slice(0, son)

  let govde = kalan
  let sonrakiBolum: string[] | null = null
  for (let i = Math.max(0, kalan.length - 3); i < kalan.length; i++) {
    if (paragrafTuru(kalan[i]) !== 'bolum') continue
    let bas = i
    if (bas >= 1 && paragrafTuru(kalan[bas - 1]) === 'bolum') bas -= 1
    else if (bas >= 2 && buyukHarfliAd(kalan[bas - 1]) && paragrafTuru(kalan[bas - 2]) === 'bolum') bas -= 2
    const bolum = kalan.slice(bas)
    if (!bolum.some((x) => MADDE_BASI.test(x.trim()))) {
      govde = kalan.slice(0, bas)
      sonrakiBolum = bolum
    }
    break
  }

  // Not zinciri "(Ek:RG-…) (Mülga:RG-…)" ya da "(Değişik:RG-…) (İptal: Anayasa Mahkemesinin …)" biçiminde
  // olabilir; son kaldırma işareti belirleyicidir. Kaldırma işareti yoksa madde mülga sayılmaz.
  let mulga: Mulga | false = false
  if (govde.length > 0 && govde.every((x) => paragrafTuru(x) === 'not')) {
    const isaretler = govde.join(' ').match(/\(\s*(Mülga|İptal)[^:]*:/g)
    if (isaretler) mulga = isaretler[isaretler.length - 1].includes('İptal') ? 'iptal' : 'mulga'
  }
  return { govde, sonrakiBolum, dipnotlar, mulga }
}

/** Paragrafı satır içi dipnot işaretlerine ("[12]") göre böler; boş parçalar atılır. */
export function dipnotIsaretle(p: string): DipnotParcasi[] {
  return p
    .split(/(\[\d+\])/)
    .filter((x) => x !== '')
    .map((x) => ({ metin: x, dipnot: /^\[\d+\]$/.test(x) }))
}
