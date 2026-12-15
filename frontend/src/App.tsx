import { Navigate, Route, Routes } from "react-router"
import AccountPage from "./pages/AccountPage.tsx"
import LoginPage from "./pages/LoginPage.tsx"
import RegisterPage from "./pages/RegisterPage.tsx"
import "./App.css"

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<AccountPage />} />
      <Route path="/register" element={<RegisterPage />} />
      <Route path="/login" element={<LoginPage />} />
      <Route path="*" element={<Navigate to="/login" replace />} />
    </Routes>
  )
}
