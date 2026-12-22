import { useState } from "react"
import type { FormEvent } from "react"
import { CircleAlert, CircleCheck, Mail, UserPlus } from "lucide-react"
import { Link } from "react-router"
import { ApiError, errorMessages, registerUser } from "../api.ts"
import AuthLayout from "../components/AuthLayout.tsx"
import PasswordField from "../components/PasswordField.tsx"

export default function RegisterPage() {
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")
  const [passwordConfirmation, setPasswordConfirmation] = useState("")
  const [messages, setMessages] = useState<string[]>([])
  const [done, setDone] = useState(false)
  const [pending, setPending] = useState(false)

  async function onSubmit(event: FormEvent) {
    event.preventDefault()
    setDone(false)
    setMessages([])

    if (password !== passwordConfirmation) {
      setMessages(["パスワードが一致しません。"])
      return
    }

    setPending(true)

    try {
      await registerUser(email, password, passwordConfirmation)
      setDone(true)
      setPassword("")
      setPasswordConfirmation("")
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
    <AuthLayout title="新規登録">
      <p className="lead">大学のメールアドレスで Campass に登録します。</p>
      <form onSubmit={onSubmit}>
        <label>
          <span className="field-label">
            <Mail size={16} aria-hidden="true" />
            メールアドレス
          </span>
          <input
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            required
          />
        </label>
        <PasswordField
          label="パスワード"
          autoComplete="new-password"
          value={password}
          onChange={setPassword}
        />
        <PasswordField
          label="パスワード（確認）"
          autoComplete="new-password"
          value={passwordConfirmation}
          onChange={setPasswordConfirmation}
        />
        <button type="submit" className="primary" disabled={pending}>
          <UserPlus size={18} aria-hidden="true" />
          登録する
        </button>
      </form>
      {done && (
        <p className="notice" role="status">
          <CircleCheck size={18} aria-hidden="true" />
          確認メールを送りました。リンクを開いてからログインしてください。
        </p>
      )}
      {messages.length > 0 && (
        <ul className="errors" role="alert">
          {messages.map((message) => (
            <li key={message}>
              <CircleAlert size={16} aria-hidden="true" />
              {message}
            </li>
          ))}
        </ul>
      )}
      <p className="switch">
        登録済みの人は <Link to="/login">ログイン</Link>
      </p>
    </AuthLayout>
  )
}
