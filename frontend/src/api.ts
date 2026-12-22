const API_BASE = "http://localhost:3000"

export class ApiError extends Error {
  readonly status: number
  readonly errors: Record<string, string[]>

  constructor(status: number, errors: Record<string, string[]>) {
    super("API request failed")
    this.status = status
    this.errors = errors
  }
}

type ErrorBody = {
  errors?: Record<string, string[]>
}

async function request<T>(path: string, init: RequestInit = {}): Promise<T> {
  const headers = new Headers(init.headers)
  headers.set("Accept", "application/json")
  if (init.body) headers.set("Content-Type", "application/json")

  const response = await fetch(`${API_BASE}${path}`, { ...init, headers })
  const body = (await response.json().catch(() => ({}))) as T & ErrorBody

  if (!response.ok) {
    throw new ApiError(response.status, body.errors ?? {})
  }

  return body
}

export function registerUser(email: string, password: string, passwordConfirmation: string) {
  return request<{ email: string }>("/users", {
    method: "POST",
    body: JSON.stringify({
      user: { email, password, password_confirmation: passwordConfirmation },
    }),
  })
}

export function createSession(email: string, password: string) {
  return request<{ email: string; token: string }>("/session", {
    method: "POST",
    body: JSON.stringify({ session: { email, password } }),
  })
}

export function fetchMe(token: string) {
  return request<{ email: string }>("/me", {
    headers: { Authorization: `Bearer ${token}` },
  })
}

export type Listing = {
  id: number
  title: string
  course_name: string
  condition: string
  compensation: string
  compensation_note: string | null
  note: string | null
  price_yen: number | null
}

export type ListingInput = {
  title: string
  course_name: string
  condition: string
  compensation: string
  compensation_note: string | null
  note: string | null
  price_yen: number | null
}

export function fetchListings(token: string) {
  return request<Listing[]>("/listings", {
    headers: { Authorization: `Bearer ${token}` },
  })
}

export function createListing(token: string, listing: ListingInput) {
  return request<Listing>("/listings", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}` },
    body: JSON.stringify({ listing }),
  })
}

const VALIDATION_COPY: Record<string, string> = {
  "email must be a university email address": "大学のメールアドレスを入力してください。",
  "email has already been taken": "このメールアドレスはすでに登録されています。",
  "email can't be blank": "メールアドレスを入力してください。",
  "email is invalid": "メールアドレスの形式が正しくありません。",
  "password can't be blank": "パスワードを入力してください。",
  "password is too long": "パスワードが長すぎます。",
  "password_confirmation can't be blank": "確認用のパスワードを入力してください。",
  "password_confirmation doesn't match Password": "パスワードが一致しません。",
  "title can't be blank": "書名を入力してください。",
  "course_name can't be blank": "講義名を入力してください。",
  "condition is not included in the list": "状態を選んでください。",
  "compensation is not included in the list": "対価を選んでください。",
  "compensation_note can't be blank": "その他の内容を入力してください。",
  "note is too long (maximum is 1000 characters)": "補足は1000文字以内にしてください。",
  "price_yen is not a number": "金額を入力してください。",
  "price_yen must be greater than 0": "金額は1円以上にしてください。",
}

export function errorMessages(error: ApiError): string[] {
  return Object.entries(error.errors).flatMap(([field, messages]) =>
    messages.map((message) => {
      const raw = `${field} ${message}`
      return VALIDATION_COPY[raw] ?? raw
    }),
  )
}
