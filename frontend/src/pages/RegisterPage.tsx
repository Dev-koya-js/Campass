import { useState } from "react"
import type { FormEvent } from "react"
import { Link } from "react-router"
import { ApiError, errorMessages, registerUser } from "../api.ts"

export default function RegisterPage() {
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")
  const [messages, setMessages] = useState<string[]>([])
  const [done, setDone] = useState(false)
  const [pending, setPending] = useState(false)

  async function onSubmit(event: FormEvent) {
    event.preventDefault()
    setPending(true)
    setDone(false)
    setMessages([])

    try {
      await registerUser(email, password)
      setDone(true)
      setPassword("")
    } catch (error) {
      if (error instanceof ApiError) {
        setMessages(errorMessages(error))
      } else {
        setMessages(["登録できませんでした。しばらくしてからもう一度試してください。"])
      }
    } finally {
      setPending(false)
    }
  }

  return (
    <section className="card">
      <h1>新規登録</h1>
      <p className="lead">大学のメールアドレスで Campass に登録します。</p>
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
            autoComplete="new-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            required
          />
        </label>
        <button type="submit" disabled={pending}>
          登録する
        </button>
      </form>
      {done && (
        <p className="notice" role="status">
          確認メールを送りました。リンクを開いてからログインしてください。
        </p>
      )}
      {messages.length > 0 && (
        <ul className="errors" role="alert">
          {messages.map((message) => (
            <li key={message}>{message}</li>
          ))}
        </ul>
      )}
      <p className="switch">
        登録済みの人は <Link to="/login">ログイン</Link>
      </p>
    </section>
  )
}
