import { useEffect, useState } from "react"
import { BookOpen } from "lucide-react"
import { useNavigate } from "react-router"
import { ApiError, fetchListings } from "../api.ts"
import type { Listing } from "../api.ts"
import AppLayout from "../components/AppLayout.tsx"
import { clearToken, readToken } from "../session.ts"

export default function ListingsPage() {
  const navigate = useNavigate()
  const token = readToken()
  const [listings, setListings] = useState<Listing[] | null>(null)
  const [message, setMessage] = useState("")

  useEffect(() => {
    if (!token) return

    let active = true
    fetchListings(token)
      .then((items) => {
        if (active) setListings(items)
      })
      .catch((error: unknown) => {
        if (!active) return
        if (error instanceof ApiError && error.status === 401) {
          clearToken()
          navigate("/login", { replace: true })
          return
        }
        setMessage("一覧を読み込めませんでした。しばらくしてからもう一度試してください。")
      })

    return () => {
      active = false
    }
  }, [navigate, token])

  return (
    <AppLayout>
      <main className="listings">
        <h1>同じ大学の出品</h1>
        {message && (
          <p className="errors" role="alert">
            {message}
          </p>
        )}
        {listings && listings.length === 0 && (
          <p className="empty">同じ大学の出品はまだありません。</p>
        )}
        {listings && listings.length > 0 && (
          <ul className="listing-list">
            {listings.map((listing) => (
              <li key={listing.id} className="listing-card">
                <p className="listing-title">
                  <BookOpen size={18} aria-hidden="true" />
                  {listing.title}
                </p>
                <p className="listing-course">{listing.course_name}</p>
                <p className="listing-meta">
                  <span>{listing.condition}</span>
                  <span>{compensationLabel(listing)}</span>
                </p>
                {listing.note && <p className="listing-note">{listing.note}</p>}
              </li>
            ))}
          </ul>
        )}
        {!listings && !message && <p className="empty">読み込み中です。</p>}
      </main>
    </AppLayout>
  )
}

function compensationLabel(listing: Listing) {
  if (listing.compensation === "現金" && listing.price_yen !== null) {
    return `現金 ${listing.price_yen.toLocaleString("ja-JP")}円`
  }
  if (listing.compensation === "その他" && listing.compensation_note) {
    return `その他（${listing.compensation_note}）`
  }
  return listing.compensation
}
