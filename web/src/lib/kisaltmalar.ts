// Kanun kısaltmaları -> kanun numarası. scripts/web_veri_uret.py içindeki KISALTMALAR ile aynı tutulmalıdır
// (src/test/arama.test.ts bunu meta.json üzerinden denetler).
export const KISALTMALAR: Record<string, string> = {
  AY: '2709',
  ANAYASA: '2709',
  TBK: '6098',
  HMK: '6100',
  İİK: '2004',
  TCK: '5237',
  CMK: '5271',
  TMK: '4721',
  TTK: '6102',
  İYUK: '2577',
  DMK: '657',
  GVK: '193',
  VUK: '213',
  KVKK: '6698',
  'İŞ K.': '4857',
  İŞK: '4857',
  KVK: '5520',
  KDVK: '3065',
  AATUHK: '6183',
  SSGSSK: '5510',
  CGTİK: '5275',
  KMK: '634',
  TKHK: '6502',
  SPKN: '6362',
  TEBK: '7201',
  'AVUKATLIK K.': '1136',
  'NOTERLİK K.': '1512',
  'İMAR K.': '3194',
  'KABAHATLER K.': '5326',
}

/** Kanun numarasından bilinen kısaltma(lar). */
export function kisaltmaBul(no: string): string[] {
  return Object.entries(KISALTMALAR)
    .filter(([, n]) => n === no)
    .map(([k]) => k)
}
