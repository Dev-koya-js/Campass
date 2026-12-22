import type { ReactNode } from "react"
import { BookOpen } from "lucide-react"

type AuthLayoutProps = {
  title: string
  children: ReactNode
}

export default function AuthLayout({ title, children }: AuthLayoutProps) {
  return (
    <div className="auth">
      <header className="auth-intro">
        <p className="auth-brand">
          <BookOpen size={28} aria-hidden="true" />
          Campass
        </p>
        <p className="auth-tagline">
          同じ大学の学生同士で、
          <br />
          教科書を手渡しする
        </p>
      </header>
      <section className="auth-panel">
        <h1>{title}</h1>
        {children}
      </section>
    </div>
  )
}
