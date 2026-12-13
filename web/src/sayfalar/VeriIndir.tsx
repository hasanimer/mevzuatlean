import { useState } from 'react'
import { useVeri, veriYolu } from '../lib/veri'
import type { Meta } from '../lib/tipler'
import { Yuklemeli } from '../bilesenler/Durum'
import { baytBicim, tarihBicim } from '../lib/bicim'

const GH = 'https://github.com/hasanimer/mevzuatlean'
const SITE_URL = 'https://mevzuat.hasanimer.com'

// Atıf bilgisi deponun kökündeki CITATION.cff dosyasından alınmıştır; orası değişirse burası da güncellenir.
const ATIF = {
  yazarSoyad: 'Akın',
  yazarAd: 'Hasan İmer',
  yazarKisa: 'Akın, H. İ.',
  baslik: 'MevzuatLean: Türk kanunlarında mülga hükümlere kalmış atıfların Lean 4 ile kanıtlı denetimi',
  surum: '0.1.0',
  yayinTarihi: '2026-12-11',
}

function bugun(): { tr: string; iso: string } {
  const d = new Date()
  const iki = (n: number) => String(n).padStart(2, '0')
  return { tr: `${iki(d.getDate())}.${iki(d.getMonth() + 1)}.${d.getFullYear()}`, iso: `${d.getFullYear()}-${iki(d.getMonth() + 1)}-${iki(d.getDate())}` }
}

function KopyalaDugmesi({ metin, ad }: { metin: string; ad: string }) {
  const [ileti, setIleti] = useState('')
  return (
    <span className="inline-flex items-center gap-2">
      <button
        type="button"
        className="text-sm border border-cizgi-guclu px-2.5 py-1 rounded-sm bg-yuzey-2 hover:bg-yuzey"
        onClick={() => {
          if (!navigator.clipboard) {
            setIleti('Tarayıcı kopyalamaya izin vermedi; metni seçip kopyalayın.')
            return
          }
          navigator.clipboard.writeText(metin).then(
            () => setIleti(`${ad} kopyalandı.`),
            () => setIleti('Kopyalanamadı; metni seçip kopyalayın.'),
          )
        }}
      >
        {ad} kopyala
      </button>
      <span role="status" className="text-xs text-soluk">
        {ileti}
      </span>
    </span>
  )
}

/** Önerilen akademik atıf biçimi (metin ve BibTeX); veri sürümüne (commit) sabitlenir. */
function AtifBolumu({ m }: { m: Meta }) {
  const tarih = bugun()
  const kisa = m.commit ? m.commit.slice(0, 7) : null
  const yil = (m.commit_tarihi ?? ATIF.yayinTarihi).slice(0, 4)
  const sabitAdres = m.commit ? `${GH}/tree/${m.commit}` : GH
  const metin =
    `${ATIF.yazarKisa} (${yil}). ${ATIF.baslik} (Sürüm ${ATIF.surum}; veri sürümü ${kisa ?? 'bilinmiyor'}) ` +
    `[Yazılım ve veri seti]. ${SITE_URL}. Kaynak kod ve veri: ${sabitAdres}. Erişim tarihi: ${tarih.tr}.`
  const bibtex = [
    `@misc{akin_mevzuatlean_${yil},`,
    `  author       = {${ATIF.yazarSoyad}, ${ATIF.yazarAd}},`,
    `  title        = {{${ATIF.baslik}}},`,
    `  year         = {${yil}},`,
    `  version      = {${ATIF.surum}},`,
    `  howpublished = {\\url{${sabitAdres}}},`,
    `  url          = {${SITE_URL}},`,
    `  note         = {Yazılım ve veri seti; veri sürümü ${m.commit ?? 'bilinmiyor'}; erişim tarihi ${tarih.iso}},`,
    `}`,
  ].join('\n')
  return (
    <section aria-labelledby="i-atif" className="space-y-3">
      <h2 id="i-atif" className="text-xl">
        Nasıl atıf yapılır?
      </h2>
      <p className="text-sm m-0 max-w-prose">
        Bu veriyi bir yazıda kullanırsanız aşağıdaki biçimle atıf yapın. Sayılar veri sürümüne göre değişebileceği için
        atıfta veri sürümünü (commit karmasını) ve erişim tarihini belirtin. Erişim tarihi, sayfayı açtığınız gün olarak
        doldurulmuştur.
      </p>
      <div>
        <h3 className="text-base font-sans font-semibold m-0 mb-1">Metin içinde (APA biçimine yakın)</h3>
        <p className="kirilabilir text-sm font-serif border-l-2 border-cizgi-guclu pl-3 m-0">{metin}</p>
        <div className="mt-1">
          <KopyalaDugmesi metin={metin} ad="Atıf metnini" />
        </div>
      </div>
      <div>
        <h3 className="text-base font-sans font-semibold m-0 mb-1">BibTeX</h3>
        <pre className="text-xs font-mono bg-yuzey-2 border border-cizgi p-3 m-0 whitespace-pre-wrap kirilabilir">{bibtex}</pre>
        <div className="mt-1">
          <KopyalaDugmesi metin={bibtex} ad="BibTeX kaydını" />
        </div>
      </div>
      <p className="text-sm m-0 max-w-prose">
        Tek bir kayda atıf için kaydın kimliğini ve tam adresini ekleyin. Örnek: “MevzuatLean, kayıt ML-A29, veri sürümü{' '}
        {kisa ?? 'bilinmiyor'}, <span className="kirilabilir">{SITE_URL}/#/bulgu/ML-A29</span>, erişim tarihi {tarih.tr}.”
      </p>
      <ul className="text-sm pl-5 m-0">
        <li>
          Atıf bilgisinin kaynağı:{' '}
          <a href={`${GH}/blob/${m.commit ?? 'main'}/CITATION.cff`} rel="noopener noreferrer" target="_blank">
            CITATION.cff
          </a>{' '}
          (GitHub bu dosyadan “Cite this repository” atfını üretir).
        </li>
        <li>
          Bu veri sürümüne sabitlenmiş bağlantı:{' '}
          {m.commit ? (
            <a href={sabitAdres} rel="noopener noreferrer" target="_blank" className="font-mono">
              {sabitAdres}
            </a>
          ) : (
            'commit bilgisi yok; sabit bağlantı üretilemedi.'
          )}
        </li>
      </ul>
    </section>
  )
}

export default function VeriIndir() {
  const meta = useVeri<Meta>('meta.json')
  return (
    <div className="space-y-8">
      <header>
        <h1 className="text-3xl mt-0 mb-2">Veri indirme</h1>
        <p className="text-soluk mt-0 max-w-prose">
          Dosyalar, sitede gördüğünüz verilerle aynı sürümden üretilir. “İncelenmedi” işaretli kayıtlar otomatik tarama ve dil modeli okumasından geçmiş, henüz bir kişi tarafından değerlendirilmemiştir.
        </p>
      </header>
      <Yuklemeli y={meta} ne="Dosya listesi">
        {(m) => {
          // Bağlantılar veri sürümüne (commit) sabitlenir; commit bilinmiyorsa ana dala gider.
          const ref = m.commit ?? 'main'
          return (
          <>
            <section aria-labelledby="i-ozet" className="border border-cizgi bg-yuzey p-4 text-sm space-y-1">
              <h2 id="i-ozet" className="text-lg m-0">
                Bu verinin sürümü ve lisansı
              </h2>
              <p className="m-0">
                Veri sürümü: commit <code className="font-mono">{m.commit ? m.commit.slice(0, 7) : 'bilinmiyor'}</code>
                {m.commit_tarihi && <> ({tarihBicim(m.commit_tarihi)})</>}. Kanun metinlerinin indirildiği tarih:{' '}
                {m.kulliyat_tarihi ?? 'bilinmiyor'}.
              </p>
              <p className="m-0">
                Lisans: kod <strong>MIT</strong>, veri ve belgeler <strong>CC BY 4.0</strong>. Kullanırken kaynak gösterin; önerilen biçim
                aşağıdaki “Nasıl atıf yapılır?” bölümündedir.
              </p>
            </section>
            <section aria-labelledby="i-dosyalar">
              <h2 id="i-dosyalar" className="text-xl">
                Dosyalar
              </h2>
              <table className="w-full text-sm border-collapse">
                <thead>
                  <tr className="border-b border-cizgi-guclu text-left">
                    <th scope="col" className="py-1.5 pr-3">Dosya</th>
                    <th scope="col" className="py-1.5 pr-3">Biçim</th>
                    <th scope="col" className="py-1.5 pr-3">İçerik</th>
                    <th scope="col" className="py-1.5 text-right">Boyut</th>
                  </tr>
                </thead>
                <tbody>
                  {m.indirmeler.map((d) => (
                    <tr key={d.dosya} className="border-b border-cizgi">
                      <th scope="row" className="py-1.5 pr-3 font-normal text-left">
                        <a href={veriYolu(d.dosya)} download>
                          {d.dosya.replace('indir/', '')}
                        </a>
                      </th>
                      <td className="py-1.5 pr-3">{d.bicim}</td>
                      <td className="py-1.5 pr-3 text-soluk">{d.aciklama}</td>
                      <td className="py-1.5 text-right sayi">{baytBicim(d.bayt)}</td>
                    </tr>
                  ))}
                  <tr className="border-b border-cizgi">
                    <th scope="row" className="py-1.5 pr-3 font-normal text-left">
                      <a href={`${GH}/tree/${ref}/MevzuatLean`} rel="noopener noreferrer" target="_blank">
                        Lean kaynak dosyaları
                      </a>
                    </th>
                    <td className="py-1.5 pr-3">Lean 4</td>
                    <td className="py-1.5 pr-3 text-soluk">
                      GitHub’daki MevzuatLean/ dizini; zip için{' '}
                      <a href={m.commit ? `${GH}/archive/${m.commit}.zip` : `${GH}/archive/refs/heads/main.zip`} rel="noopener noreferrer">
                        deponun arşivi
                      </a>
                      .
                    </td>
                    <td className="py-1.5 text-right">—</td>
                  </tr>
                </tbody>
              </table>
            </section>

            <section aria-labelledby="i-sozluk">
              <h2 id="i-sozluk" className="text-xl">
                Veri sözlüğü
              </h2>
              <p className="text-sm m-0 mb-2">İndirilen dosyalardaki alan adlarının (sütunların) açıklaması.</p>
              <details className="text-sm">
                <summary className="cursor-pointer">Alanları göster ({Object.keys(m.veri_sozlugu).length})</summary>
                <dl className="grid md:grid-cols-[12rem_1fr] gap-x-4 gap-y-1.5 text-sm m-0 mt-2">
                  {Object.entries(m.veri_sozlugu).map(([k, v]) => (
                    <div key={k} className="contents">
                      <dt className="font-mono">{k}</dt>
                      <dd className="m-0">{v}</dd>
                    </div>
                  ))}
                </dl>
              </details>
            </section>

            <section aria-labelledby="i-yontem">
              <h2 id="i-yontem" className="text-xl">
                Yöntem raporu
              </h2>
              <ul className="text-sm pl-5">
                <li>
                  <a href={`${GH}/blob/${ref}/docs/YONTEM.md`} rel="noopener noreferrer" target="_blank">
                    docs/YONTEM.md
                  </a>{' '}
                  (yöntem ve ölçümler)
                </li>
                <li>
                  <a href={`${GH}/blob/${ref}/README.md`} rel="noopener noreferrer" target="_blank">
                    README.md
                  </a>
                </li>
                <li>
                  <a href={`${GH}/blob/main/scripts/web_veri_uret.py`} rel="noopener noreferrer" target="_blank">
                    scripts/web_veri_uret.py
                  </a>{' '}
                  (bu sitenin verisini üreten betik; bağlantı güncel sürüme gider)
                </li>
              </ul>
            </section>

            <AtifBolumu m={m} />

            <p className="text-sm">
              Kanun metinleri {m.kulliyat_tarihi ?? 'bilinmeyen bir tarihte'} indirildi; bu sitedeki veri{' '}
              {m.uretim_zamani ? tarihBicim(m.uretim_zamani) : 'bilinmeyen bir tarihte'} üretildi.
            </p>

            <section aria-labelledby="i-lisans">
              <h2 id="i-lisans" className="text-xl">
                Lisanslar
              </h2>
              <ul className="text-sm pl-5">
                <li>
                  Kod (betikler, Lean dosyaları, bu web arayüzü): <strong>MIT</strong> (
                  <a href={`${GH}/blob/${ref}/LICENSE`} rel="noopener noreferrer" target="_blank">
                    LICENSE
                  </a>
                  ).
                </li>
                <li>
                  Veri ve belgeler (results/, outputs/, docs/ ve bu sayfadaki indirmeler): <strong>CC BY 4.0</strong> (
                  <a href={`${GH}/blob/${ref}/LICENSE-DATA.md`} rel="noopener noreferrer" target="_blank">
                    LICENSE-DATA.md
                  </a>
                  ). Paylaşabilir ve uyarlayabilirsiniz; kaynak göstermeniz gerekir (bkz. “Nasıl atıf yapılır?” bölümü).
                </li>
                <li>
                  Kanun metinleri resmî metindir (mevzuat.gov.tr, Resmî Gazete); lisans bu metinler üzerinde hak iddia etmez.
                </li>
              </ul>
            </section>
          </>
          )
        }}
      </Yuklemeli>
    </div>
  )
}
