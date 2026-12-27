export type Parca = { metin: string; vurgu: boolean }

function kacis(s: string): string {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
}

/**
 * Atıf cümlesinde hedefi gösteren ifadeyi bulur: "<no> sayılı ... Kanunun 2 nci maddesi" ya da "209 uncu madde".
 * Bulamazsa yalnız kanun numarasını vurgular; o da yoksa metni olduğu gibi döndürür.
 */
export function atifVurgula(metin: string, kanunNo: string | null, maddeler: string[] = []): Parca[] {
  if (!metin) return []
  const araliklar: [number, number][] = []
  const numaralar = maddeler
    .map((m) => /(\d{1,4})/.exec(m)?.[1])
    .filter((x): x is string => Boolean(x))
  for (const n of numaralar) {
    const re = new RegExp(
      `(?:\\b(?:ek|geçici|mükerrer|EK|GEÇİCİ|MÜKERRER|Ek|Geçici|Mükerrer)\\s+)?\\b${kacis(n)}(?:\\s*/\\s*[A-ZÇĞİÖŞÜ])?\\s*['’]?\\s*(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü|ünci|\\.)?\\s*(?:ve\\s+\\d+\\s*(?:inci|ıncı|nci|ncı|uncu|üncü)?\\s*)?madde\\w*`,
      'g',
    )
    let m: RegExpExecArray | null
    while ((m = re.exec(metin))) araliklar.push([m.index, m.index + m[0].length])
  }
  if (kanunNo) {
    const re = new RegExp(`\\b${kacis(kanunNo)}\\s+sayılı`, 'g')
    let m: RegExpExecArray | null
    while ((m = re.exec(metin))) araliklar.push([m.index, m.index + m[0].length])
  }
  if (!araliklar.length) return [{ metin, vurgu: false }]
  araliklar.sort((a, b) => a[0] - b[0])
  const birlesik: [number, number][] = []
  for (const r of araliklar) {
    const son = birlesik[birlesik.length - 1]
    if (son && r[0] <= son[1]) son[1] = Math.max(son[1], r[1])
    else birlesik.push([...r])
  }
  const out: Parca[] = []
  let i = 0
  for (const [b, s] of birlesik) {
    if (b > i) out.push({ metin: metin.slice(i, b), vurgu: false })
    out.push({ metin: metin.slice(b, s), vurgu: true })
    i = s
  }
  if (i < metin.length) out.push({ metin: metin.slice(i), vurgu: false })
  return out
}
