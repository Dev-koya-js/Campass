# frozen_string_literal: true

require "test_helper"

class ListingTest < ActiveSupport::TestCase
  test "accepts a cash listing with a price" do
    listing = build_listing(compensation: "現金", price_yen: 1200)

    assert listing.valid?
  end

  test "rejects a cash listing without a positive price" do
    listing = build_listing(compensation: "現金", price_yen: nil)

    assert_not listing.valid?
    assert_includes listing.errors[:price_yen], "is not a number"
  end

  test "clears the price when the compensation is not cash" do
    listing = build_listing(compensation: "無料", price_yen: 500)

    assert listing.valid?
    assert_nil listing.price_yen
  end

  test "accepts cafeteria and juice without a quantity" do
    listing = build_listing(compensation: "学食")

    assert listing.valid?

    listing.compensation = "ジュース"
    assert listing.valid?
  end

  test "requires a note when the compensation is other" do
    listing = build_listing(compensation: "その他", compensation_note: "")

    assert_not listing.valid?
    assert_includes listing.errors[:compensation_note], "can't be blank"

    listing.compensation_note = "ノート1冊"
    assert listing.valid?
  end

  test "rejects an unknown condition" do
    listing = build_listing(condition: "不明")

    assert_not listing.valid?
    assert_includes listing.errors[:condition], "is not included in the list"
  end

  private

  def build_listing(**attributes)
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password", confirmed_at: Time.current)

    Listing.new(
      {
        user: user,
        title: "線形代数入門",
        course_name: "線形代数",
        condition: "書き込みなし",
        compensation: "無料",
        compensation_note: nil,
        price_yen: nil
      }.merge(attributes)
    )
  end
end
