import type { ReactNode } from "react"
import { BookOpen, LogOut, Plus } from "lucide-react"
import { Link, Navigate, useNavigate } from "react-router"
import { clearToken, readToken } from "../session.ts"

type AppLayoutProps = {
  children: ReactNode
}

export default function AppLayout({ children }: AppLayoutProps) {
  const navigate = useNavigate()
  const token = readToken()

  if (!token) return <Navigate to="/login" replace />

  function logout() {
    clearToken()
    navigate("/login")
  }

  return (
    <div className="app-shell">
      <header className="app-header">
        <Link to="/" className="app-brand">
          <BookOpen size={24} aria-hidden="true" />
          Campass
        </Link>
        <nav className="app-nav">
          <Link to="/listings/new" className="app-link">
            <Plus size={18} aria-hidden="true" />
            出品する
          </Link>
          <button type="button" className="app-logout" onClick={logout}>
            <LogOut size={18} aria-hidden="true" />
            ログアウト
          </button>
        </nav>
      </header>
      {children}
    </div>
  )
}
