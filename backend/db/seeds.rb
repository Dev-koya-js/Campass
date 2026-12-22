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

  tokyo = User.find_by!(email: "student@g.ecc.u-tokyo.ac.jp")
  tohoku = User.find_by!(email: "student@g.tohoku-gakuin.ac.jp")

  [
    [ tokyo, "線形代数入門", "線形代数", "書き込みなし", "現金", 1500 ],
    [ tokyo, "ミクロ経済学", "経済学", "書き込みあり", "ジュース1本", nil ],
    [ tohoku, "プログラミング基礎", "情報科学", "傷や汚れあり", "無料", nil ]
  ].each do |user, title, course_name, condition, compensation, price_yen|
    listing = user.listings.find_or_initialize_by(title: title)
    listing.course_name = course_name
    listing.condition = condition
    listing.compensation = compensation
    listing.price_yen = price_yen
    listing.save!
  end
end
