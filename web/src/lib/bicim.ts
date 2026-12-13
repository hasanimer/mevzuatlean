const SAYI = new Intl.NumberFormat('tr-TR')

/** Sayıyı Türkçe biçimde yazar; değer yoksa null döner (çağıran "veri yok" gösterir). */
export function sayiBicim(n: number | null | undefined): string | null {
  if (n === null || n === undefined || Number.isNaN(n)) return null
  return SAYI.format(n)
}

/** '2013-07-12' -> '12.07.2013'; ISO zaman damgası da kabul edilir. */
export function tarihBicim(s: string | null | undefined): string | null {
  if (!s) return null
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(s)
  if (!m) return s
  return `${m[3]}.${m[2]}.${m[1]}`
}

export function zamanBicim(s: string | null | undefined): string | null {
  if (!s) return null
  const d = new Date(s)
  if (Number.isNaN(d.getTime())) return s
  return d.toLocaleString('tr-TR', { dateStyle: 'long', timeStyle: 'short' })
}

/** Madde anahtarını okunur yazar: 'EK 3' -> 'Ek m. 3', 'GEÇİCİ 2' -> 'Geçici m. 2', '210' -> 'm. 210'. */
export function maddeEtiketi(anahtar: string | null | undefined): string {
  if (!anahtar) return ''
  const m = /^(EK|GEÇİCİ|GEÇICI)\s+(.+)$/i.exec(anahtar)
  if (m) return `${m[1].toUpperCase().startsWith('EK') ? 'Ek' : 'Geçici'} m. ${m[2]}`
  return `m. ${anahtar}`
}

/** maddeEtiketi'nin cümle içi biçimi: ek ve geçici maddeler küçük harfle ('EK 3' -> 'ek m. 3'). */
export function maddeEtiketiCumle(anahtar: string | null | undefined): string {
  return maddeEtiketi(anahtar).replace(/^(Ek|Geçici) /, (x) => x.toLocaleLowerCase('tr'))
}

export function baytBicim(n: number): string {
  if (n < 1024) return `${n} B`
  if (n < 1024 * 1024) return `${(n / 1024).toLocaleString('tr-TR', { maximumFractionDigits: 0 })} KB`
  return `${(n / 1024 / 1024).toLocaleString('tr-TR', { maximumFractionDigits: 1 })} MB`
}

/** Kanun adını başlık biçimine yakınlaştırır (veri büyük harflidir). */
export function adBicim(ad: string | null | undefined): string {
  if (!ad) return ''
  const kucuk = new Set(['ve', 'ile', 'veya', 'ya', 'da', 'de', 'ki', 'için', 'hakkında', 'dair', 'ilişkin'])
  return ad
    .toLocaleLowerCase('tr')
    .split(' ')
    .map((w, i) => (i > 0 && kucuk.has(w) ? w : w.charAt(0).toLocaleUpperCase('tr') + w.slice(1)))
    .join(' ')
}

export function kanunEtiketi(k: { no: string | null; ad: string | null; tertip?: string | null } | null | undefined): string {
  if (!k || !k.no) return k?.ad ? adBicim(k.ad) : 'Bilinmeyen düzenleme'
  return `${k.no} sayılı ${k.ad ? adBicim(k.ad) : 'düzenleme (adı bilinmiyor)'}`
}
