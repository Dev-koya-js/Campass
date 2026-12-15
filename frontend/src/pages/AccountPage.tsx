import { useEffect, useState } from "react"
import { Navigate, useNavigate } from "react-router"
import { fetchMe } from "../api.ts"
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
    <section className="card">
      <h1>Campass</h1>
      {email ? (
        <p className="lead">{email}</p>
      ) : (
        <p className="lead">読み込み中です。</p>
      )}
      <button type="button" onClick={logout}>
        ログアウト
      </button>
    </section>
  )
}
