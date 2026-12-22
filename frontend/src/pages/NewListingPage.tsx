import { useState } from "react"
import type { FormEvent } from "react"
import { CircleAlert } from "lucide-react"
import { Link, useNavigate } from "react-router"
import { ApiError, createListing, errorMessages } from "../api.ts"
import AppLayout from "../components/AppLayout.tsx"
import { clearToken, readToken } from "../session.ts"

const CONDITIONS = ["書き込みなし", "書き込みあり", "傷や汚れあり"]
const COMPENSATIONS = ["現金", "無料", "学食", "ジュース", "その他"]

export default function NewListingPage() {
  const navigate = useNavigate()
  const token = readToken()
  const [title, setTitle] = useState("")
  const [courseName, setCourseName] = useState("")
  const [condition, setCondition] = useState(CONDITIONS[0])
  const [compensation, setCompensation] = useState(COMPENSATIONS[1])
  const [priceYen, setPriceYen] = useState("")
  const [compensationNote, setCompensationNote] = useState("")
  const [note, setNote] = useState("")
  const [messages, setMessages] = useState<string[]>([])
  const [pending, setPending] = useState(false)

  async function onSubmit(event: FormEvent) {
    event.preventDefault()
    if (!token) return

    setPending(true)
    setMessages([])

    try {
      await createListing(token, {
        title,
        course_name: courseName,
        condition,
        compensation,
        compensation_note: compensation === "その他" ? compensationNote : null,
        note: note.trim() || null,
        price_yen: compensation === "現金" ? Number(priceYen) : null,
      })
      navigate("/")
    } catch (error) {
      if (error instanceof ApiError && error.status === 401) {
        clearToken()
        navigate("/login", { replace: true })
        return
      }
      if (error instanceof ApiError) {
        setMessages(errorMessages(error))
      } else {
        setMessages(["出品できませんでした。しばらくしてからもう一度試してください。"])
      }
    } finally {
      setPending(false)
    }
  }

  return (
    <AppLayout>
      <main className="listing-form-page">
        <h1>出品する</h1>
        <p className="lead">同じ大学の学生に、教科書を出します。</p>
        <form onSubmit={onSubmit}>
          <label>
            書名
            <input value={title} onChange={(event) => setTitle(event.target.value)} required />
          </label>
          <label>
            講義名
            <input value={courseName} onChange={(event) => setCourseName(event.target.value)} required />
          </label>
          <label>
            状態
            <select value={condition} onChange={(event) => setCondition(event.target.value)}>
              {CONDITIONS.map((item) => (
                <option key={item} value={item}>
                  {item}
                </option>
              ))}
            </select>
          </label>
          <label>
            対価
            <select value={compensation} onChange={(event) => setCompensation(event.target.value)}>
              {COMPENSATIONS.map((item) => (
                <option key={item} value={item}>
                  {item}
                </option>
              ))}
            </select>
          </label>
          {compensation === "現金" && (
            <label>
              金額（円）
              <input
                type="number"
                min="1"
                step="1"
                value={priceYen}
                onChange={(event) => setPriceYen(event.target.value)}
                required
              />
            </label>
          )}
          {compensation === "その他" && (
            <label>
              その他の内容
              <input
                value={compensationNote}
                onChange={(event) => setCompensationNote(event.target.value)}
                required
              />
            </label>
          )}
          <label>
            補足
            <textarea
              value={note}
              onChange={(event) => setNote(event.target.value)}
              maxLength={1000}
              rows={4}
              placeholder="受け渡し場所や、本の状態の補足など"
            />
          </label>
          <button type="submit" className="primary" disabled={pending}>
            出品する
          </button>
        </form>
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
          <Link to="/">一覧へ戻る</Link>
        </p>
      </main>
    </AppLayout>
  )
}
