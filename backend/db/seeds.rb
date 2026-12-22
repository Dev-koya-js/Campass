# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# 開発用。画面からすぐログインできるように、確認済みの大学メールを置く。
# パスワードはどれも password。
if Rails.env.development?
  [
    "student@g.ecc.u-tokyo.ac.jp",
    "student@g.tohoku-gakuin.ac.jp"
  ].each do |email|
    User.find_or_create_by!(email: email) do |user|
      user.password = "password"
      user.confirmed_at = Time.current
    end
  end
end
