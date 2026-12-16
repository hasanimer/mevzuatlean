import { Link, useParams } from 'react-router-dom'
import { useEffect, type MouseEvent, type ReactNode } from 'react'
import { useVeri } from '../lib/veri'
import type { DenetimOzeti, Hukum, KayitAyrinti, Teorem } from '../lib/tipler'
import { VeriYok, Yuklemeli } from '../bilesenler/Durum'
import TeoremBaglantisi from '../bilesenler/TeoremBaglantisi'
import { atifVurgula } from '../lib/vurgu'
import { kanunEtiketi, maddeEtiketi, tarihBicim } from '../lib/bicim'
import {
  AYM_KARAR,
  DENETIM_DURUM,
  HAT_ONCESI_DURUM,
  KESINLIK,
  ONCELIK_KURAL,
  SORU_AD,
  YOLLAMA_TARAMASI,
  YZ_KARAR,
  bulguKisaca,
  etiket,
  kodlariCevir,
  olayYazi,
  yollamaDurumu,
} from '../lib/etiketler'

function Vurgulu({ metin, no, maddeler }: { metin: string; no: string | null; maddeler: string[] }) {
  return (
    <>
      {atifVurgula(metin, no, maddeler).map((p, i) =>
        p.vurgu ? (
          <mark key={i} className="atif-vurgu">
            {p.metin}
          </mark>
        ) : (
          <span key={i}>{p.metin}</span>
        ),
      )}
    </>
  )
}

function Bolum({ id, baslik, children }: { id: string; baslik: string; children: ReactNode }) {
  return (
    <section aria-labelledby={id} className="pt-2">
      <div className="bolum-cizgi-baslik">
        <h2 id={id}>{baslik}</h2>
      </div>
      {children}
    </section>
  )
}

function Etiket({ ad, deger, vurgulu }: { ad: string; deger: ReactNode; vurgulu?: boolean }) {
  return (
    <div
      className={`px-3.5 py-2.5 rounded-xl border shadow-2xs ${
        vurgulu ? 'border-bordo/40 border-t-2 border-t-bordo bg-bordo-zemin/45' : 'border-cizgi bg-yuzey'
      }`}
    >
      <dt className="font-mono text-[0.68rem] uppercase tracking-wider text-soluk">{ad}</dt>
      <dd className="m-0 mt-0.5 text-sm font-semibold text-metin">{deger}</dd>
    </div>
  )
}

function HukumKutusu({
  rol,
  kanun,
  madde,
  hukum,
  vurguNo,
  vurguMaddeler,
  bos,
}: {
  rol: string
  kanun: { id: string | null; no: string | null; ad: string | null; tertip?: string | null }
  madde: string | null
  hukum: Hukum | null
  vurguNo?: string | null
  vurguMaddeler?: string[]
  bos: string
}) {
  return (
    <div className="kart-yuzey p-5 min-w-0">
      <p className="font-mono text-[0.68rem] uppercase tracking-[0.11em] text-bordo font-semibold m-0">{rol}</p>
      <h3 className="text-lg sm:text-xl mt-1.5 mb-1">
        {kanun.id ? <Link to={`/kanun/${kanun.id}`}>{kanunEtiketi(kanun)}</Link> : kanunEtiketi(kanun)}
      </h3>
      <p className="text-sm m-0 mb-3 pb-2.5 border-b border-cizgi/80">
        {madde ? (
          kanun.id && hukum ? (
            <Link to={`/kanun/${kanun.id}/m/${encodeURIComponent(hukum.madde)}`} className="font-medium">{maddeEtiketi(hukum.madde)}</Link>
          ) : (
            <span className="font-medium">{madde.includes(',') ? `m. ${madde}` : maddeEtiketi(madde)}</span>
          )
        ) : (
          <span className="text-soluk">Kanun düzeyinde atıf (madde belirtilmemiş)</span>
        )}
        {kanun.tertip && <span className="text-soluk"> · {kanun.tertip}. tertip</span>}
        {hukum?.baslik && <span className="text-soluk"> · {hukum.baslik}</span>}
      </p>
      {hukum ? (
        <div className="hukum-metni font-serif leading-relaxed text-[1.01rem] max-h-[28rem] overflow-auto pr-1.5">
          {hukum.metin.split('\n\n').map((p, i) => (
            <p key={i}>{vurguNo !== undefined ? <Vurgulu metin={p} no={vurguNo ?? null} maddeler={vurguMaddeler ?? []} /> : p}</p>
          ))}
          {hukum.kisaltildi && <p className="text-soluk text-xs font-sans">Metin kısaltıldı; tamamı kanun sayfasında.</p>}
          <p className="text-xs text-soluk font-sans pt-2 border-t border-cizgi/60">
            Metin, projenin mevzuat.gov.tr'den indirdiği kopyadan alındı (dosya: <code className="font-mono">{hukum.kaynak}</code>).
          </p>
        </div>
      ) : (
        <VeriYok>{bos}</VeriYok>
      )}
    </div>
  )
}

type TeoremAyrinti = Teorem & { onerme_dogal?: string; kanit_disi?: string[]; model_varsayimlari?: string[] }

function TeoremKart({ t }: { t: TeoremAyrinti }) {
  const maddeler = t.onerme_dogal ? t.onerme_dogal.split(/\s*∧\s*/).filter(Boolean) : []
  return (
    <li className="kart-yuzey p-4 border-l-3 border-l-[var(--inceleme)]">
      {maddeler.length > 0 && (
        <>
          <p className="m-0 font-mono text-[0.7rem] uppercase tracking-wider text-[var(--inceleme)] font-semibold">
            Denetlenen önerme (düz Türkçe)
          </p>
          <ul className="pl-5 mt-1.5 mb-3 text-sm space-y-1">
            {maddeler.map((m, i) => (
              <li key={i}>{m}</li>
            ))}
          </ul>
        </>
      )}
      <p className="m-0 text-sm">
        <code className="font-mono break-all px-1.5 py-0.5 rounded bg-yuzey-2 text-metin">{t.ad}</code>{' '}
        <span className="text-soluk text-xs">({t.tur === 'tarama' ? 'eski model' : t.tur.startsWith('hukuk') ? 'genişletilmiş model' : t.tur.replace(/_/g, ' ')})</span>
      </p>
      {t.dosya && (
        <p className="m-0 mt-1 text-xs">
          <TeoremBaglantisi url={t.url}>{t.dosya}#L{t.satir}</TeoremBaglantisi>
        </p>
      )}
      {t.onerme && (
        <details className="mt-2.5 text-sm">
          <summary className="cursor-pointer font-medium text-lacivert-acik hover:text-bordo">Lean önermesi (biçimsel metin)</summary>
          <pre className="text-xs bg-zemin border border-cizgi rounded-lg p-3 mt-2 mb-0 overflow-x-auto whitespace-pre-wrap break-words font-mono leading-relaxed">{t.onerme}</pre>
        </details>
      )}
      {t.not && <p className="text-sm text-bordo mt-1 mb-0">{t.not}</p>}
      {(t.kanit_disi?.length || t.model_varsayimlari?.length) && (
        <details className="mt-2 text-sm">
          <summary className="cursor-pointer">Teoremin kanıtlamadıkları ve model varsayımları</summary>
          {t.kanit_disi && (
            <>
              <p className="font-semibold mb-1">Kanıt dışı</p>
              <ul className="pl-5 mt-0">
                {t.kanit_disi.map((x, i) => (
                  <li key={i}>{x}</li>
                ))}
              </ul>
            </>
          )}
          {t.model_varsayimlari && (
            <>
              <p className="font-semibold mb-1">Model varsayımları</p>
              <ul className="pl-5 mt-0">
                {t.model_varsayimlari.map((x, i) => (
                  <li key={i}>{x}</li>
                ))}
              </ul>
            </>
          )}
        </details>
      )}
    </li>
  )
}

function DenetimGorunumu({ d }: { d: DenetimOzeti }) {
  const isaretli = d.kategoriler.filter((c) => c.durum === 'var' || c.durum === 'aday')
  const diger = d.kategoriler.filter((c) => c.durum !== 'var' && c.durum !== 'aday')
  return (
    <div className="space-y-4 text-sm">
      <div>
        <h4 className="text-base mt-0 mb-1">Sekiz soru</h4>
        <dl className="m-0 space-y-2">
          {d.sorular.map((q) => (
            <div key={q.anahtar}>
              <dt className="font-semibold">{SORU_AD[q.anahtar] ?? q.anahtar}</dt>
              <dd className="m-0">
                {q.cevap ? kodlariCevir(q.cevap) : 'Veri yok.'}
                {(q.dayanak || q.kesinlik) && (
                  <span className="block text-xs text-soluk">
                    {q.kesinlik && <>Dayanağı: {etiket(KESINLIK, q.kesinlik)}. </>}
                    {kodlariCevir(q.dayanak)}
                  </span>
                )}
              </dd>
            </div>
          ))}
        </dl>
      </div>
      <div>
        <h4 className="text-base mt-0 mb-1">İşaret çıkan sorun kategorileri</h4>
        {isaretli.length ? (
          <ul className="pl-5 m-0 space-y-1">
            {isaretli.map((c) => (
              <li key={c.anahtar}>
                <strong>{c.ad}</strong>: {etiket(DENETIM_DURUM, c.durum)}
                {c.kesinlik && <span className="text-soluk"> · dayanağı: {etiket(KESINLIK, c.kesinlik)}</span>}
                {c.dayanak && <span className="block text-soluk">{kodlariCevir(c.dayanak)}</span>}
              </li>
            ))}
          </ul>
        ) : (
          <VeriYok>Hiçbir kategoride “var” ya da “aday” işareti yok.</VeriYok>
        )}
        {diger.length > 0 && (
          <details className="mt-2">
            <summary className="cursor-pointer">Öteki {diger.length} kategori</summary>
            <ul className="pl-5 mt-1">
              {diger.map((c) => (
                <li key={c.anahtar}>
                  {c.ad}: {etiket(DENETIM_DURUM, c.durum)}
                  {c.dayanak && <span className="block text-soluk">{kodlariCevir(c.dayanak)}</span>}
                </li>
              ))}
            </ul>
          </details>
        )}
      </div>
      <p className="text-xs text-soluk m-0">
        Kaynak: <code className="font-mono">{d.kaynak}</code>. Kategoriler otomatik kurallarla üretilir; “aday” sonuçlar insan
        doğrulaması gerektirir.
      </p>
    </div>
  )
}

type KayitDosyasi = KayitAyrinti & {
  kaldirma?: { kaldiran_duzenleme?: string | null; kaldirma_turu?: string | null; kaldirma_tarihi?: string | null; tarih_turu?: string | null; serh?: string | null } | null
  yeni_karsilik_hukum?: unknown
  duzeltmeler?: string[]
  atif_olusturma_tarihi?: string | null
  atif_olusturma_tarihi_notu?: string | null
}

/** Hash yönlendirmesi kullanıldığı için çapa bağlantısı adresi değiştirmeden bölüme kaydırır. */
function bolumeGit(e: MouseEvent<HTMLAnchorElement>, id: string) {
  e.preventDefault()
  document.getElementById(id)?.scrollIntoView()
}

function leanDegeri(k: KayitDosyasi): string {
  const eski = k.sonuc ? (k.sonuc_ad ?? k.sonuc) : 'önerme yok'
  if (k.hukuk_hedef_durumu_ad) return `Eski model: ${eski} · Genişletilmiş model: ${k.hukuk_hedef_durumu_ad}`
  return k.sonuc_ad ?? (k.teoremler.length ? 'önerme var' : 'önerme yok')
}

function Kisaca({ k }: { k: KayitDosyasi }) {
  const { cumleler, yollamali } = bulguKisaca(k)
  return (
    <section
      aria-labelledby="b-kisaca"
      className={`border-l-4 px-4 py-3 ${yollamali ? 'border-lacivert bg-yuzey' : 'border-bordo bg-bordo-zemin'}`}
    >
      <h2 id="b-kisaca" className="text-lg mt-0 mb-1">
        Kısaca
      </h2>
      <p className="m-0 max-w-prose">{cumleler.join(' ')}</p>
      {k.resmi_kaynaklar.length > 0 ? (
        <p className="mt-2 mb-0 text-sm">
          Resmî metin (mevzuat.gov.tr):{' '}
          {k.resmi_kaynaklar.map((r, i) => (
            <span key={`${r.url}#${i}`}>
              {i > 0 && ' · '}
              <a href={r.url} rel="noopener noreferrer" target="_blank">
                {r.ad}
              </a>
            </span>
          ))}
        </p>
      ) : (
        <p className="mt-2 mb-0 text-sm text-soluk">Resmî metin bağlantısı yok (hedef mülga ya da külliyat dışı).</p>
      )}
    </section>
  )
}

export default function BulguSayfasi() {
  const { kimlik } = useParams()
  const gecerli = kimlik && /^ML-[AH]\d{1,5}$/.test(kimlik) ? kimlik : null
  const kayit = useVeri<KayitDosyasi>(gecerli ? `kayit/${gecerli}.json` : null)
  useEffect(() => {
    if (gecerli) document.title = `${gecerli} · MevzuatLean`
  }, [gecerli])

  return (
    <Yuklemeli
      y={kayit}
      ne="Kayıt"
      yok={
        <div>
          <h1 className="text-2xl">Kayıt bulunamadı</h1>
          <p>
            “{kimlik}” kimlikli bir kayıt bu veri sürümünde yok. Kimlikler <code className="font-mono">ML-A&lt;aday no&gt;</code> (tarama) ve{' '}
            <code className="font-mono">ML-H&lt;no&gt;</code> (ilk elle derlenen liste) biçimindedir. Yalnız sorunlu sayılan kayıtların sayfası
            vardır.
          </p>
        </div>
      }
    >
      {(k) => {
        const yz = k.yz_okumasi
        const insan = k.insan_dogrulama
        const hedefMaddeGosterim = k.hedef.madde_gosterim
        const karsilikSorusu = k.denetim?.sorular.find((x) => x.anahtar === 's6_karsilik_hukum') ?? null
        const yollamali = k.yollama_var === true
        const nitelik = /yollama/i.test(k.tur_ad)
          ? ''
          : k.yollama_var === true
            ? ' (kayıtta yollama hükmü var)'
            : k.yollama_var === false
              ? ' (yollama hükmü tespit edilemedi)'
              : ''
        return (
          <article className="space-y-6">
            <header className="space-y-4">
              <div>
                <p className="text-sm text-soluk m-0">
                  Bulgu / <span className="font-mono">{k.kimlik}</span> ·{' '}
                  {k.kume === 'tarama' ? 'tam külliyat taraması' : 'ilk elle derlenen liste (hat öncesi)'}
                </p>
                <h1 className="text-2xl md:text-3xl mt-1 mb-0">
                  <span className="sayi">{k.kaynak.no ?? 'Yönetmelik'}</span>
                  {k.kaynak.madde_gosterim && <> {maddeEtiketi(k.kaynak.madde)}</>} → <span className="sayi">{k.hedef.no ?? '?'}</span>
                  {hedefMaddeGosterim && <> m. {hedefMaddeGosterim}</>}
                  <span className={`block text-lg font-normal mt-1 ${yollamali ? 'text-soluk' : 'text-bordo'}`}>
                    {k.tur_ad}
                    {nitelik}
                  </span>
                </h1>
              </div>

              <Link className="inline-block" to={'/harita?inceleme=' + k.kimlik}>İnceleme grafını aç →</Link>
              <Kisaca k={k} />

              <dl className="grid gap-2 grid-cols-2 md:grid-cols-5 m-0">
                <Etiket ad="Sorun türü (aday)" deger={k.tur_ad} vurgulu={!yollamali} />
                <Etiket ad="Biçimsel denetim (Lean)" deger={leanDegeri(k)} />
                <Etiket ad="Genel yollama" deger={yollamaDurumu(k.yollama_var)} />
                <Etiket
                  ad="Yapay zekâ okuması"
                  deger={yz ? etiket(YZ_KARAR, yz.karar, yz.karar_ad) : k.hat_oncesi_durum ? etiket(HAT_ONCESI_DURUM, k.hat_oncesi_durum) : 'yok'}
                />
                <Etiket ad="Hukukçu incelemesi" deger={insan.durum} vurgulu={insan.durum === 'incelenmedi' && !yollamali} />
              </dl>
              <details className="text-sm">
                <summary className="cursor-pointer">“Biçimsel denetim (Lean)”, “eski model” ve “genişletilmiş model” ne demek?</summary>
                <div className="mt-2 max-w-prose space-y-2">
                  <p className="m-0">
                    Lean, bir bilgisayar kanıt aracıdır. Burada yalnız kanun metninden çıkarılan durumu denetler: atıf metinde var mı,
                    hedef madde metne göre mülga mı ya da yok mu, kayıtlı bir yollama hükmü var mı. Atfın hukuki sonucunu ve
                    yorumunu denetlemez.
                  </p>
                  <p className="m-0">
                    <strong>Eski model</strong> maddeleri yalnız numarasıyla tanır. <strong>Genişletilmiş model</strong> ek, geçici ve
                    mükerrer maddeleri ve harfli madde numaralarını (ör. 41/G) da tanır. İki model farklı sonuç verirse ikisi de
                    gösterilir.
                  </p>
                </div>
              </details>
              <nav aria-label="Bu sayfada" className="text-sm">
                <span className="text-soluk">Bu sayfada: </span>
                {(
                  [
                    ['b-hukumler', 'Kaynak ve hedef hüküm'],
                    ['b-yollama', 'Yollama ve kaldırma'],
                    ['b-zaman', 'Zaman çizelgesi'],
                    ['b-teknik', 'Teknik ayrıntılar'],
                  ] as const
                ).map(([id, ad], i) => (
                  <span key={id}>
                    {i > 0 && ' · '}
                    <a href={`#${id}`} onClick={(e) => bolumeGit(e, id)}>
                      {ad}
                    </a>
                  </span>
                ))}
              </nav>
            </header>

            <section aria-labelledby="b-hukumler" className="border-t border-cizgi pt-4">
              <h2 id="b-hukumler" className="text-xl mt-0 mb-2">
                Kaynak ve hedef hüküm
              </h2>
              {k.ozet && (
                <div className="mb-4">
                  <p className="mt-0 mb-1 max-w-prose">{k.ozet}</p>
                  {yz?.gerekce && yz.gerekce !== k.ozet && <p className="mt-0 mb-1 max-w-prose">{yz.gerekce}</p>}
                  <p className="text-xs text-soluk m-0">
                    {yz ? 'Açıklama: yapay zekâ (dil modeli) okumasının gerekçesi.' : 'Açıklama: ilk elle derlenen listedeki not.'}
                  </p>
                </div>
              )}
              {k.kaynak.serbest_metin && (
                <p className="text-sm">
                  <span className="text-soluk">Atfı yapan (listedeki kayıt): </span>
                  {k.kaynak.serbest_metin}
                  <br />
                  <span className="text-soluk">Atıf yapılan (listedeki kayıt): </span>
                  {k.hedef.serbest_metin}
                </p>
              )}
              {k.alinti_atif && (
                <blockquote className={`m-0 mb-4 border-l-4 pl-4 font-serif text-lg leading-relaxed ${yollamali ? 'border-cizgi-guclu' : 'border-bordo'}`}>
                  <Vurgulu metin={k.alinti_atif} no={k.hedef.no} maddeler={k.hedef.maddeler} />
                  <footer className="text-xs text-soluk font-sans mt-1">Atıf cümlesi (kanun metninde birebir bulunduğu kodla denetlendi). Vurgu: atıf ifadesi.</footer>
                </blockquote>
              )}
              <div className="grid gap-4 md:grid-cols-2">
                <HukumKutusu
                  rol="Atfı yapan hüküm"
                  kanun={k.kaynak}
                  madde={k.kaynak.madde}
                  hukum={k.kaynak_hukum}
                  vurguNo={k.hedef.no}
                  vurguMaddeler={k.hedef.maddeler}
                  bos="Kaynak hükmün metni külliyatta bulunamadı ya da kaynak bir yönetmeliktir."
                />
                <HukumKutusu
                  rol="Atıf yapılan hüküm"
                  kanun={k.hedef}
                  madde={hedefMaddeGosterim}
                  hukum={k.hedef_hukum}
                  bos={
                    k.tur === 'hedef madde yok'
                      ? 'Hedef madde ayrıştırılmış metinde yok (sorunun kendisi bu olabilir).'
                      : 'Hedef hükmün metni külliyatta bulunamadı (mülga kanunun metni indirilmemiş ya da kanun düzeyinde atıf).'
                  }
                />
              </div>
            </section>

            <Bolum id="b-yollama" baslik="Yollama hükmü, kaldırma ve öncelik">
              <div className="grid gap-6 md:grid-cols-2 text-sm">
                <div className="space-y-2">
                  <h3 className="text-base mt-0 mb-1">Yollama hükmü</h3>
                  {k.yollama && (k.yollama.hukum || k.yollama.alinti) ? (
                    <>
                      {k.yollama.hukum && (
                        <p className="m-0">
                          <strong>{k.yollama.hukum}</strong>
                        </p>
                      )}
                      {k.yollama.alinti && <blockquote className="m-0 border-l-2 border-cizgi-guclu pl-3 font-serif">{k.yollama.alinti}</blockquote>}
                    </>
                  ) : (
                    <VeriYok>
                      {k.yollama_var === false ? 'Bu atfı karşılayan bir yollama hükmü tespit edilemedi.' : 'Yollama hükmü kaydı yok.'}
                    </VeriYok>
                  )}
                  {k.yollama_taramasi && (
                    <div>
                      <p className="m-0">
                        Kaldıran düzenlemelerin taranması: {etiket(YOLLAMA_TARAMASI, k.yollama_taramasi.durum)}.
                        {k.yollama_taramasi.okunan.length > 0 && <> Okunan: {k.yollama_taramasi.okunan.join(', ')}.</>}
                        {k.yollama_taramasi.okunamayan.length > 0 && <> Okunamayan: {k.yollama_taramasi.okunamayan.join(', ')}.</>}
                      </p>
                      {k.yollama_taramasi.cumleler.length > 0 && (
                        <details className="mt-1">
                          <summary className="cursor-pointer">Bulunan atıf cümleleri ({k.yollama_taramasi.cumle_sayisi})</summary>
                          <ul className="pl-5">
                            {k.yollama_taramasi.cumleler.map((c, i) => (
                              <li key={i} className="font-serif">
                                {c}
                              </li>
                            ))}
                          </ul>
                        </details>
                      )}
                    </div>
                  )}
                  <h3 className="text-base mt-3 mb-1">Yeni karşılık hüküm</h3>
                  {k.yeni_karsilik_hukum ? (
                    <p className="m-0">{typeof k.yeni_karsilik_hukum === 'string' ? k.yeni_karsilik_hukum : JSON.stringify(k.yeni_karsilik_hukum)}</p>
                  ) : karsilikSorusu ? (
                    <p className="m-0">
                      {karsilikSorusu.cevap ?? 'Veri yok.'}
                      {karsilikSorusu.kesinlik && <span className="block text-xs text-soluk">Dayanağı: {etiket(KESINLIK, karsilikSorusu.kesinlik)}</span>}
                    </p>
                  ) : (
                    <VeriYok>Yeni karşılık hükmü tespit edilmedi ya da kaydedilmedi.</VeriYok>
                  )}
                </div>
                <div className="space-y-2">
                  <h3 className="text-base mt-0 mb-1">Kaldırma (ilga ya da iptal) dayanağı</h3>
                  {k.mulga_eden || k.alinti_mulga || k.kaldirma?.kaldirma_tarihi ? (
                    <>
                      {k.mulga_eden && (
                        <p className="m-0">
                          Kaldıran düzenleme: <strong>{k.mulga_eden}</strong>
                        </p>
                      )}
                      {k.kaldirma?.kaldirma_tarihi && (
                        <p className="m-0">
                          Tarih: <span className="sayi">{tarihBicim(k.kaldirma.kaldirma_tarihi)}</span>{' '}
                          <span className="text-soluk">({k.kaldirma.tarih_turu ?? 'tarih türü belirtilmemiş'})</span>
                        </p>
                      )}
                      {k.alinti_mulga && <blockquote className="m-0 border-l-2 border-cizgi-guclu pl-3 font-serif">{k.alinti_mulga}</blockquote>}
                    </>
                  ) : (
                    <VeriYok>Kaldıran düzenleme kaydı yok.</VeriYok>
                  )}
                  {k.aym && (
                    <p className="m-0">
                      Anayasa Mahkemesi iptal kontrolü (yapay zekâ okuması): <strong>{etiket(AYM_KARAR, k.aym.karar)}</strong>
                      {k.aym.aciklama && <span className="block text-soluk">{k.aym.aciklama}</span>}
                    </p>
                  )}
                  {k.belirsiz_nedeni && <p className="m-0 text-bordo">Belirsizlik nedeni: {k.belirsiz_nedeni}</p>}
                  <h3 className="text-base mt-3 mb-1">İnceleme önceliği</h3>
                  {k.oncelik ? (
                    <p className="m-0">
                      <strong>{k.oncelik}</strong>
                      {k.denetim?.oncelik?.kural && ONCELIK_KURAL[k.denetim.oncelik.kural] && (
                        <span>: {ONCELIK_KURAL[k.denetim.oncelik.kural].charAt(0).toLocaleLowerCase('tr') + ONCELIK_KURAL[k.denetim.oncelik.kural].slice(1)}.</span>
                      )}
                    </p>
                  ) : (
                    <VeriYok>Öncelik bu kayıt için atanmadı.</VeriYok>
                  )}
                  {k.denetim?.oncelik?.gerekce && k.denetim.oncelik.gerekce.length > 0 && (
                    <ul className="pl-5 my-1">
                      {k.denetim.oncelik.gerekce.map((g, i) => (
                        <li key={i}>{kodlariCevir(g)}</li>
                      ))}
                    </ul>
                  )}
                  {k.denetim?.oncelik?.sinirlilik?.map((g, i) => (
                    <p key={i} className="m-0 text-xs text-soluk">
                      {g}
                    </p>
                  ))}
                </div>
              </div>
            </Bolum>

            <Bolum id="b-zaman" baslik="Zaman çizelgesi">
              {k.zaman_cizelgesi.length ? (
                <ol className="list-none p-0 m-0 border-l-2 border-cizgi-guclu">
                  {k.zaman_cizelgesi.map((o, i) => (
                    <li key={i} className="relative pl-4 pb-3">
                      <span aria-hidden="true" className={`absolute -left-[5px] top-1.5 w-2 h-2 ${o.rol === 'ilga' ? 'bg-bordo' : 'bg-lacivert'}`} />
                      <span className="sayi font-semibold">{tarihBicim(o.tarih)}</span> · {olayYazi(o.olay)}
                      <span className="block text-xs text-soluk">{o.kaynak}</span>
                    </li>
                  ))}
                </ol>
              ) : (
                <VeriYok />
              )}
              <p className="text-xs text-soluk">
                {k.atif_olusturma_tarihi_notu
                  ? `Atfın yazıldığı tarih: ${k.atif_olusturma_tarihi_notu.replace(/\.?$/, '.')} `
                  : 'Atfı yapan hükmün yürürlüğe giriş tarihi çıkarılmadı. '}
                Kanun kabul tarihleri künyeden, kaldırma tarihleri şerhten alınmıştır; bunlar yürürlük tarihi olmayabilir.
              </p>
            </Bolum>

            {k.ek_ciftler && k.ek_ciftler.length > 0 && (
              <Bolum id="b-ek" baslik="Aynı bulgudaki diğer atıf çiftleri">
                <ul className="text-sm pl-5 m-0">
                  {k.ek_ciftler.map((c, i) => (
                    <li key={i}>
                      {c.kaynak_no ?? 'yönetmelik'} m. {c.kaynak_madde} → {c.hedef_no} {c.hedef_madde ? `m. ${c.hedef_madde}` : ''}
                    </li>
                  ))}
                </ul>
              </Bolum>
            )}

            <details id="b-teknik" className="border-t border-cizgi pt-4">
              <summary className="cursor-pointer text-xl font-serif">Teknik ayrıntılar</summary>
              <div className="space-y-6 mt-4">
                <section aria-labelledby="b-denetim">
                  <h3 id="b-denetim" className="text-lg mt-0 mb-2">
                    Bulgu denetimi (otomatik kurallar)
                  </h3>
                  {k.denetim ? (
                    <DenetimGorunumu d={k.denetim} />
                  ) : (
                    <VeriYok>Bulgu denetimi dosyası (results/denetim/bulgu_denetimi.json) bu sürümde yok.</VeriYok>
                  )}
                </section>

                <section aria-labelledby="b-lean">
                  <h3 id="b-lean" className="text-lg mt-0 mb-2">
                    Lean teoremi
                  </h3>
                  {k.teoremler.length ? (
                    <ul className="list-none p-0 m-0 space-y-2">
                      {k.teoremler.map((t) => (
                        <TeoremKart key={t.ad} t={t} />
                      ))}
                    </ul>
                  ) : (
                    <VeriYok>{k.teorem_yok_nedeni ? `Teorem yok: ${k.teorem_yok_nedeni}.` : 'Bu kayda bağlı Lean teoremi yok.'}</VeriYok>
                  )}
                </section>

                <section aria-labelledby="b-insan">
                  <h3 id="b-insan" className="text-lg mt-0 mb-2">
                    Okuma ve inceleme kaydı
                  </h3>
                  <dl className="grid grid-cols-1 sm:grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-sm m-0">
                    <dt className="text-soluk">Hukukçu incelemesi</dt>
                    <dd className="m-0">
                      {insan.durum}
                      {insan.inceleyen || insan.tarih ? ` (${insan.inceleyen ?? '—'}, ${insan.tarih ?? '—'})` : ''}
                      {insan.insan_inceleme_sayisi ? ` · ${insan.insan_inceleme_sayisi} inceleme kaydı` : ''}
                      {insan.gorus_ayriligi ? ' · görüş ayrılığı var' : ''}
                    </dd>
                    <dt className="text-soluk">Yapay zekâ okuması</dt>
                    <dd className="m-0">
                      {yz ? (
                        <>
                          {etiket(YZ_KARAR, yz.karar, yz.karar_ad)}{' '}
                          {yz.kaynak && (
                            <span className="text-soluk">
                              (<code className="font-mono">{yz.kaynak}</code>)
                            </span>
                          )}
                        </>
                      ) : (
                        'yok'
                      )}
                    </dd>
                    {insan.yz_inceleme && (
                      <>
                        <dt className="text-soluk">Yapay zekâ ikinci incelemesi</dt>
                        <dd className="m-0">
                          {insan.yz_inceleme.son_durum ?? '—'} ({insan.yz_inceleme.sayi} kayıt; hukukçu incelemesi sayılmaz)
                        </dd>
                      </>
                    )}
                  </dl>
                  <p className="text-xs text-soluk">
                    Yapay zekâ okuması ile hukukçu incelemesi ayrı tutulur. İnceleme kayıtları{' '}
                    <code className="font-mono">inceleme/kayitlar.jsonl</code> dosyasından okunur.
                  </p>
                </section>

                {k.duzeltmeler && k.duzeltmeler.length > 0 && (
                  <section aria-labelledby="b-duzeltme">
                    <h3 id="b-duzeltme" className="text-lg mt-0 mb-2">
                      Veri düzeltmeleri
                    </h3>
                    <ul className="text-sm pl-5 mt-0">
                      {k.duzeltmeler.map((d, i) => (
                        <li key={i}>{d}</li>
                      ))}
                    </ul>
                  </section>
                )}
              </div>
            </details>

            <p className="text-xs text-soluk">
              Kalıcı bağlantı:{' '}
              <code className="font-mono kirilabilir">
                {typeof window !== 'undefined' ? `${window.location.origin}${window.location.pathname}` : ''}#/bulgu/{k.kimlik}
              </code>
            </p>
          </article>
        )
      }}
    </Yuklemeli>
  )
}
