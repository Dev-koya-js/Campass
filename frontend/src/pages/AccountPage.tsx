import { useEffect, useState } from "react"
import { LogOut, Mail } from "lucide-react"
import { Navigate, useNavigate } from "react-router"
import { fetchMe } from "../api.ts"
import AuthLayout from "../components/AuthLayout.tsx"
import { clearToken, readToken } from "../session.ts"

export default function AccountPage() {
  const navigate = useNavigate()
  const token = readToken()
  const [email, setEmail] = useState<string | null>(null)
  const [rejected, setRejected] = useState(false)

  useEffect(() => {
    if (!token) return

    let active = true
    fetchMe(token)
      .then((me) => {
        if (active) setEmail(me.email)
      })
      .catch(() => {
        clearToken()
        if (active) setRejected(true)
      })

    return () => {
      active = false
    }
  }, [token])

  if (!token || rejected) return <Navigate to="/login" replace />

  function logout() {
    clearToken()
    navigate("/login")
  }

  return (
    <AuthLayout title="アカウント">
      {email ? (
        <p className="lead account-email">
          <Mail size={18} aria-hidden="true" />
          {email}
        </p>
      ) : (
        <p className="lead">読み込み中です。</p>
      )}
      <button type="button" className="primary" onClick={logout}>
        <LogOut size={18} aria-hidden="true" />
        ログアウト
      </button>
    </AuthLayout>
  )
}
