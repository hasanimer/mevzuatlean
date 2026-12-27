import { Link } from 'react-router-dom'
import { useVeri } from '../lib/veri'
import type { Meta } from '../lib/tipler'
import { sayiBicim } from '../lib/bicim'

const GH = 'https://github.com/hasanimer/mevzuatlean/blob/main'

/** meta.json'un bu sayfada kullanılan, ortak tiplerde henüz bulunmayan alanları (hepsi isteğe bağlı). */
interface Kapsam {
  listede: number | null
  farkli_numara: number | null
  ayni_numarali_eski: number | null
  indirilen: number | null
  indirilemeyen: number | null
  indirilemeyen_nedeni: string | null
  okunamayan: number | null
  taranan: number | null
}
type MetaEk = Meta & {
  kapsam?: Kapsam
  ag_ozeti: Meta['ag_ozeti'] & { dugum_durum?: { listede: number; mulga: number; bilinmiyor: number }; listede_baglantisiz?: number }
  dagilim_kumesi?: { toplam: number; disarida: { kimlik: string; neden: string }[] }
}

/** Sayı varsa Türkçe biçimde, yoksa "bilinmiyor". */
function say(n: number | null | undefined): string {
  return sayiBicim(n) ?? 'bilinmiyor'
}

function KanunSayilari({ m }: { m: MetaEk }) {
  const k = m.kapsam
  const d = m.ag_ozeti.dugum_durum
  const sorunlu = m.sayaclar.sorunlu_aday?.deger
  const disarida = m.dagilim_kumesi?.disarida ?? []
  return (
    <section aria-labelledby="y-kapsam">
      <h2 id="y-kapsam" className="text-xl">
        Kanun ve kayıt sayıları: hangi sayı neyi gösterir?
      </h2>
      <p className="mt-0">Sitede geçen kanun sayılarının hepsi aynı zincirden çıkar: listedeki kanunlardan metni indirilenler alınır, bunlardan okunamayanlar çıkarılır, kalanlar taranır.</p>
      {k ? (
        <ol className="pl-5 space-y-1">
          <li>
            <strong className="sayi">{say(k.listede)}</strong>: yürürlükteki kanun listesindeki kayıt sayısı ({say(k.farkli_numara)} farklı
            numara; {say(k.ayni_numarali_eski)} numarada aynı numarayı taşıyan eski bir kanun da listede).
          </li>
          <li>
            <strong className="sayi">{say(k.indirilen)}</strong>: metni indirilen kanun. Aradaki {say(k.indirilemeyen)} kanunun nedeni:{' '}
            {k.indirilemeyen_nedeni ?? 'fark yok'}
          </li>
          <li>
            <strong className="sayi">{say(k.okunamayan)}</strong>: indirilen ama sayfası mevzuat.gov.tr’den boş gelen, bu yüzden taranamayan
            (okunamayan) kanun.
          </li>
          <li>
            <strong className="sayi">{say(k.taranan)}</strong>: metni okunup atıfları taranan kanun (ana sayfadaki “Taranan kanun”).
          </li>
        </ol>
      ) : (
        <p className="text-soluk italic">Kapsam dökümü veride yok.</p>
      )}
      {d && (
        <p>
          Mevzuat haritasındaki <strong className="sayi">{say(m.ag_ozeti.dugum)}</strong> düğüm, başka bir kanunla en az bir atıf bağı
          olan kanunlardır: listedeki kanunlardan {say(d.listede)} tanesi, bunların atıf yaptığı mülga {say(d.mulga)} kanun ve
          listede bulunmayan, durumu bilinmeyen {say(d.bilinmiyor)} düzenleme. Listedeki kanunlardan{' '}
          {say(m.ag_ozeti.listede_baglantisiz)} tanesinin başka bir kanunla atıf bağı yoktur; haritada çizilmez.
        </p>
      )}
      <p className="mb-0">
        “Sorunlu atıf adayı” <strong className="sayi">{say(sorunlu)}</strong> kayıttır: otomatik taramada bulunanlar ve tarama
        öncesinde elle derlenip bulgu sayılanlar. Ana sayfadaki dağılım tabloları da aynı {say(sorunlu)} kayıttan hesaplanır.
        {disarida.length > 0 &&
          ` Belirsiz sayılan ${disarida.map((x) => x.kimlik).join(', ')} ${disarida.length > 1 ? 'kayıtları' : 'kaydı'} sitede yayımlanır ama bu sayıya ve tablolara girmez.`}
      </p>
    </section>
  )
}

export default function Yontem() {
  const meta = useVeri<Meta>('meta.json')
  const m = meta.durum === 'mevcut' ? (meta.veri as MetaEk) : null
  const insan = m?.sayaclar.insan_incelemesi?.deger
  return (
    <article className="space-y-10 max-w-[46rem]">
      <header>
        <h1 className="text-3xl">Yöntem ve sınırlılıklar</h1>
        <p>
          Bir atfın nasıl bulguya dönüştüğünü ve kanıtın sınırlarını inceleyin. Depoya erişiminiz varsa <a href={`${GH}/docs/YONTEM.md`} rel="noopener noreferrer" target="_blank">yöntem belgesine</a> ve{' '}
          <a href={`${GH}/README.md`} rel="noopener noreferrer" target="_blank">README</a> dosyasına da bakabilirsiniz.
        </p>
      </header>
      <section aria-labelledby="y-hat">
        <h2 id="y-hat" className="text-xl">
          Metinden kanıta
        </h2>
        <ol className="pl-5 space-y-1">
          <li>Yürürlükteki kanunların listesi ve metinleri mevzuat.gov.tr’den indirilir. Metinler Git deposunun dışında saklanır. Dosyaların bütünlüğü SHA-256 özetleriyle denetlenir.</li>
          <li>
            Yazılım madde atıflarını belirler{m ? ` (${sayiBicim(m.ag_ozeti.cikarilan_atif)} atıf)` : ''}.
            Hedef madde mülga görünüyorsa veya metinde bulunamıyorsa atfı incelemeye alır.
          </li>
          <li>Dil modeli her adayı okur. Yazılım, modelin aktardığı alıntıları kaynak metinde bire bir arar.</li>
          <li>Modelin ifade edebildiği bulgular için birer önerme üretilir. Lean 4 çekirdeği bu önermelerin kanıtlarını denetler.</li>
          <li>Tarama kayıtları ML-A, elle derlenen kayıtlar ML-H ile başlar. Her kayıtta insan incelemesinin durumu ayrıca gösterilir.</li>
        </ol>
      </section>
      <section aria-labelledby="y-lean">
        <h2 id="y-lean" className="text-xl">
          Lean neyi kanıtlar, neyi kanıtlamaz?
        </h2>
        <p>
          Lean, kanıtları bilgisayarın adım adım denetlediği bir biçimsel doğrulama aracıdır (bir “kanıt denetleyici”).
          Bu projede Python betikleri kanun metninden veri çıkarır (hangi madde neye atıf yapıyor, hangi madde mülga) ve
          bu veriyi Lean’e yazar. Lean de bu veri üzerinde belirli bir sonucun geçerli olduğunu kanıtlar.
        </p>
        <p className="mb-1">Kanun bulgularında, kullanılan modele göre şu bilgiler denetlenebilir.</p>
        <ul className="pl-5 space-y-1 mt-0">
          <li>Kaynak maddeden çıkarılan atıf listesinde hedef hükmün yer alması. Kanun adıyla yapılan bazı atıflarda bu adım kapsam dışındadır.</li>
          <li>Kaynak maddenin modeldeki yürürlük durumu.</li>
          <li>Hedef hükmün taranan metinde mülga görünmesi veya bulunamaması.</li>
          <li>Veri kümesinde atfa uyan bir yollama kaydının bulunup bulunmadığı.</li>
        </ul>
        <p>Yönetmelik ve CBK teoremleri ayrı değerlendirilir. Örneğin <Link to="/cbk/1/m/10">1 sayılı CBK’nın 10. maddesinde</Link> Lean, atfın kaydını ve hedefin dizindeki durumunu doğrular. Bu sonuç tek başına bir mevzuat sorunu göstermez.</p>
        <p className="mb-1">Aşağıdaki sorular ayrıca incelenmelidir.</p>
        <ul className="pl-5 space-y-1 mt-0">
          <li>Yazılım metni doğru ayrıştırmış mı?</li>
          <li>Atıf gerçekten belirlenen hükme mi yöneliyor?</li>
          <li>Yollama bu atfı kapsıyor mu? Atıf hangi yeni hükme yöneliyor?</li>
          <li>Taramanın bulamadığı başka bir yollama var mı?</li>
          <li>Yürürlük tarihleri, fıkralar, bentler ve Anayasa Mahkemesi kararları hukuki sonucu nasıl etkiliyor?</li>
        </ul>
        <p>
          Her teoremin kanıt dışı kalan varsayımları kayıt sayfasında listelenir. Ayrıntı:{' '}
          <a href={`${GH}/WHAT_LEAN_PROVES.md`} rel="noopener noreferrer" target="_blank">
            Lean neyi kanıtlıyor, neyi kanıtlamıyor
          </a>
          .
        </p>
      </section>
      {m && <KanunSayilari m={m} />}
      <section aria-labelledby="y-sinir">
        <h2 id="y-sinir" className="text-xl">
          Bilinen sınırlılıklar
        </h2>
        <ul className="pl-5 space-y-1">
          <li>Ek, geçici ve mükerrer maddeler ile Türkçe harfli ekler (ör. 41/İ) eski Lean modelinde ifade edilemez; atıf çıkarıcı “ek N” önekini atabilir.</li>
          <li>Fıkra ve bent düzeyi modellenmez.</li>
          <li>Kanun adıyla ya da numarasız yapılan atıfların çoğu çıkarılamaz (yalnız sınırlı bir ad sözlüğü vardır).</li>
          <li>
            Okunamayan {m?.kapsam ? say(m.kapsam.okunamayan) : ''} kanun taranmadı; TBMM metinleri yalnız alıntı aramasında
            kullanıldı.
          </li>
          <li>Anayasa Mahkemesi iptalleri yalnız dipnot sinyaliyle denetlendi; karar metinleri okunmadı.</li>
          <li>Aynı numaralı kanunlarda sayıyla yapılan atıf yeni seriye çözülür; KHK ile aynı numaralı kanunlar karışabilir.</li>
          <li>
            Kesinlik (doğru bulgu oranı) bağımsız örneklemle ölçülmedi
            {insan === 0
              ? '; insan incelemesi başlamadı.'
              : insan
                ? `; şimdiye kadar yalnız ${sayiBicim(insan)} kayıt insan incelemesinden geçti.`
                : '.'}
          </li>
          <li>Hukuk alanı ataması otomatiktir: {m?.alan_yontemi ?? 'kanun adındaki anahtar sözcüklere göre.'}</li>
          <li>Kanun ağı kanunlar arasındaki numaralı atıfları gösterir. Yönetmelik ağı ayrı bir taramaya dayanır.
            Bu ağda diğer yönetmeliklere, kanunlara, KHK ve CBK’lere yapılan atıflar ile kanunlardan gelen doğrudan atıflar yer alır.
            Genel yönetmelik çıkarma yetkisi belirli bir yönetmeliğe atıf olarak sayılmaz.</li>
        </ul>
      </section>
      <section aria-labelledby="y-terim">
        <h2 id="y-terim" className="text-xl">
          Terimler
        </h2>
        <dl className="space-y-2">
          <dt className="font-semibold">Sorunlu atıf adayı</dt>
          <dd className="m-0">Mülga ya da metinde bulunmayan bir hükme yapılmış ve dil modeli okumasında gerçek sayılmış atıf. İnsan doğrulaması yoksa aday kalır.</dd>
          <dt className="font-semibold">Yollama</dt>
          <dd className="m-0">
            Eski bir kanunu kaldıran yeni kanunun, eski kanuna yapılan atıfları kendi maddelerine yönlendiren genel hükmü
            (ör. 5510 sayılı Kanun m. 104).
          </dd>
          <dt className="font-semibold">Yollama hükmüyle karşılanan / karşılığı bulunamayan atıf</dt>
          <dd className="m-0">
            Dil modeli okumasında genel bir yollama hükmü bulunan atıflar “karşılanan”, okumada ve yollama taramasında
            yollama hükmü tespit edilemeyenler “karşılığı bulunamayan” sayılır. İkincisi yollama hükmü olmadığının
            kanıtlandığı anlamına gelmez.
          </dd>
          <dt className="font-semibold">Lean önermesi bağlanan kayıt</dt>
          <dd className="m-0">
            Kendisi için yukarıdaki türden bir Lean önermesi üretilmiş kayıt. Önerme atfın hukuki sonucunu değil, yalnız
            ayrıştırılmış metindeki durumu kanıtlar. Bu sayfayı üreten betik Lean derlemesini (lake build) ayrıca denetlemez.
          </dd>
          <dt className="font-semibold">Genişletilmiş model</dt>
          <dd className="m-0">
            Kayıt sayfalarında “genişletilmiş model” diye anılan ikinci Lean modeli (MevzuatLean.Hukuk). Eski modelden
            farklı olarak ek, geçici ve harfli maddeleri, yürürlük olaylarını, yollama kayıtlarını ve kaynak maddenin atıf
            listesini de ifade eder. İki model arasında Lean düzeyinde bir bağ yoktur; ikisi aynı kayıtlardan beslenir. Bu
            yüzden aynı kayıtta iki modelin sonucu farklı olabilir (ör. eski modelde “madde yok”, yenisinde “mülga”).
          </dd>
          <dt className="font-semibold">Dil modeli okuması ve insan incelemesi</dt>
          <dd className="m-0">İkisi ayrı alanlardır. Sitede hiçbir dil modeli okuması insan incelemesi olarak gösterilmez.</dd>
        </dl>
      </section>
      <p>
        <Link to="/indir">Veri indirme ve lisanslar</Link>
      </p>
    </article>
  )
}
