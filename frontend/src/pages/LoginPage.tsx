import { useState } from "react"
import type { FormEvent } from "react"
import { Link, useNavigate } from "react-router"
import { ApiError, createSession } from "../api.ts"
import { saveToken } from "../session.ts"

export default function LoginPage() {
  const navigate = useNavigate()
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")
  const [message, setMessage] = useState("")
  const [pending, setPending] = useState(false)

  async function onSubmit(event: FormEvent) {
    event.preventDefault()
    setPending(true)
    setMessage("")

    try {
      const session = await createSession(email, password)
      saveToken(session.token)
      navigate("/")
    } catch (error) {
      if (error instanceof ApiError && error.status === 401) {
        setMessage("メールアドレスかパスワードが違います。")
      } else if (error instanceof ApiError && error.status === 403) {
        setMessage("確認メールのリンクを開いてからログインしてください。")
      } else {
        setMessage("ログインできませんでした。しばらくしてからもう一度試してください。")
      }
    } finally {
      setPending(false)
    }
  }

  return (
    <section className="card">
      <h1>ログイン</h1>
      <p className="lead">確認済みの大学メールアドレスで入ります。</p>
      <form onSubmit={onSubmit}>
        <label>
          メールアドレス
          <input
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            required
          />
        </label>
        <label>
          パスワード
          <input
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            required
          />
        </label>
        <button type="submit" disabled={pending}>
          ログイン
        </button>
      </form>
      {message && (
        <p className="errors" role="alert">
          {message}
        </p>
      )}
      <p className="switch">
        初めての人は <Link to="/register">新規登録</Link>
      </p>
    </section>
  )
}
