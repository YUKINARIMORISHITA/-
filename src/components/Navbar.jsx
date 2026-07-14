import { Link, useLocation } from 'react-router-dom'
import { supabase } from '../lib/supabaseClient'

function Navbar() {
  const location = useLocation()

  const handleLogout = async () => {
    await supabase.auth.signOut()
  }

  return (
    <nav className="navbar">
      <div className="navbar-inner">
        <Link to="/" className="navbar-brand">
          写真日記
        </Link>

        <div className="navbar-links">
          <Link
            to="/"
            className={`navbar-link ${location.pathname === '/' ? 'active' : ''}`}
          >
            ホーム
          </Link>
          <Link
            to="/mypage"
            className={`navbar-link ${location.pathname === '/mypage' ? 'active' : ''}`}
          >
            マイページ
          </Link>
          <button onClick={handleLogout} className="navbar-link logout-button">
            ログアウト
          </button>
        </div>
      </div>
    </nav>
  )
}

export default Navbar
