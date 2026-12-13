import { Link } from 'react-router-dom'

export default function Bulunamadi() {
  return (
    <div>
      <h1 className="text-2xl">Sayfa bulunamadı</h1>
      <p>
        Bu adres bir sayfaya karşılık gelmiyor. <Link to="/">Ana sayfaya dönün</Link> ya da <Link to="/kanun">kanun arayın</Link>.
      </p>
    </div>
  )
}
