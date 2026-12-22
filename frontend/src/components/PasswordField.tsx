import { useState } from "react"
import { Eye, EyeOff, Lock } from "lucide-react"

type PasswordFieldProps = {
  label: string
  autoComplete: "new-password" | "current-password"
  value: string
  onChange: (value: string) => void
}

export default function PasswordField({ label, autoComplete, value, onChange }: PasswordFieldProps) {
  const [visible, setVisible] = useState(false)

  return (
    <label>
      <span className="field-label">
        <Lock size={16} aria-hidden="true" />
        {label}
      </span>
      <span className="input-wrap">
        <input
          type={visible ? "text" : "password"}
          autoComplete={autoComplete}
          value={value}
          onChange={(event) => onChange(event.target.value)}
          required
        />
        <button
          type="button"
          className="toggle"
          aria-label={visible ? `${label}を隠す` : `${label}を表示`}
          onClick={() => setVisible((current) => !current)}
        >
          {visible ? <EyeOff size={18} aria-hidden="true" /> : <Eye size={18} aria-hidden="true" />}
        </button>
      </span>
    </label>
  )
}
