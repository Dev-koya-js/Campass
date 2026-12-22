import { Navigate, Route, Routes } from "react-router"
import ListingsPage from "./pages/ListingsPage.tsx"
import LoginPage from "./pages/LoginPage.tsx"
import NewListingPage from "./pages/NewListingPage.tsx"
import RegisterPage from "./pages/RegisterPage.tsx"
import "./App.css"

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<ListingsPage />} />
      <Route path="/listings/new" element={<NewListingPage />} />
      <Route path="/register" element={<RegisterPage />} />
      <Route path="/login" element={<LoginPage />} />
      <Route path="*" element={<Navigate to="/login" replace />} />
    </Routes>
  )
}
