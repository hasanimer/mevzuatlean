// Hukuk alanı renkleri: açık ve koyu zeminde okunur, birbirinden ayrışan ölçülü tonlar.
export const ALAN_RENK: Record<string, string> = {
  anayasa: '#7d1f2c',
  usul: '#3b5b92',
  ceza: '#a2462f',
  vergi: '#3f7f6e',
  is_sosyal: '#b07d2b',
  ticaret: '#5d6fb4',
  temel_haklar: '#9a4f86',
  medeni: '#6c8a3a',
  guvenlik: '#56606e',
  egitim_saglik: '#2f8a9b',
  altyapi: '#8a6a4f',
  idare: '#1f3b66',
  uluslararasi: '#7a7a2e',
  diger: '#9aa0a8',
}

export const ALAN_AD_VARSAYILAN: Record<string, string> = {
  anayasa: 'Anayasa ve anayasa yargısı',
  usul: 'Usul ve yargı örgütü',
  ceza: 'Ceza ve infaz',
  vergi: 'Vergi ve kamu maliyesi',
  is_sosyal: 'İş ve sosyal güvenlik',
  ticaret: 'Ticaret, ekonomi ve finans',
  temel_haklar: 'Temel haklar, kişi ve aile',
  medeni: 'Medeni hukuk, borçlar ve eşya',
  guvenlik: 'Güvenlik ve savunma',
  egitim_saglik: 'Eğitim, kültür ve sağlık',
  altyapi: 'İmar, çevre, enerji, ulaştırma ve tarım',
  idare: 'İdare, teşkilat ve personel',
  uluslararasi: 'Uluslararası anlaşma onayı',
  diger: 'Diğer / sınıflandırılamadı',
}

export function alanRengi(a: string | null | undefined): string {
  return ALAN_RENK[a || 'diger'] || ALAN_RENK.diger
}

export function alanAdi(a: string | null | undefined): string {
  return ALAN_AD_VARSAYILAN[a || 'diger'] || a || 'Diğer'
}

export const DURUM_AD: Record<string, string> = {
  yururlukte: 'Yürürlükte (listede)',
  mulga: 'Mülga',
  bilinmiyor: 'Külliyat dışı; durumu bilinmiyor',
}
