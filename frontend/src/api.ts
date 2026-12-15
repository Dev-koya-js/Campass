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

export function registerUser(email: string, password: string) {
  return request<{ email: string }>("/users", {
    method: "POST",
    body: JSON.stringify({ user: { email, password } }),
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

export function errorMessages(error: ApiError): string[] {
  return Object.entries(error.errors).flatMap(([field, messages]) =>
    messages.map((message) => `${field} ${message}`),
  )
}
