# frozen_string_literal: true

require "test_helper"

class ListingsControllerTest < ActionDispatch::IntegrationTest
  test "returns only listings from the same university" do
    tokyo = confirmed_user("tokyo@u-tokyo.ac.jp")
    tohoku = confirmed_user("tohoku@g.tohoku-gakuin.ac.jp")
    older = create_listing(tokyo, title: "古い本", created_at: 2.days.ago)
    newer = create_listing(tokyo, title: "新しい本", created_at: 1.day.ago)
    create_listing(tohoku, title: "他大学の本")

    get listings_path, headers: auth_header(tokyo)

    assert_response :success
    assert_equal [ newer.id, older.id ], response.parsed_body.map { |listing| listing["id"] }
    assert_equal "新しい本", response.parsed_body.first["title"]
    assert_equal "線形代数", response.parsed_body.first["course_name"]
    assert_equal "書き込みなし", response.parsed_body.first["condition"]
    assert_equal "無料", response.parsed_body.first["compensation"]
    assert_nil response.parsed_body.first["price_yen"]
  end

  test "rejects a missing token on the index" do
    get listings_path

    assert_response :unauthorized
    assert_equal [ "is invalid or has expired" ], response.parsed_body.dig("errors", "token")
  end

  test "creates a listing for the logged-in user" do
    user = confirmed_user("tokyo@u-tokyo.ac.jp")

    assert_difference -> { user.listings.count }, 1 do
      post listings_path, params: {
        listing: {
          title: "線形代数入門",
          course_name: "線形代数",
          condition: "書き込みなし",
          compensation: "現金",
          price_yen: 1500,
          note: "受け渡しは図書館前でお願いします。"
        }
      }, headers: auth_header(user), as: :json
    end

    assert_response :created
    assert_equal "線形代数入門", response.parsed_body["title"]
    assert_equal 1500, response.parsed_body["price_yen"]
    assert_equal "受け渡しは図書館前でお願いします。", response.parsed_body["note"]
    assert_equal user.id, Listing.find(response.parsed_body["id"]).user_id
  end

  test "creates a listing whose compensation is other" do
    user = confirmed_user("tokyo@u-tokyo.ac.jp")

    post listings_path, params: {
      listing: {
        title: "線形代数入門",
        course_name: "線形代数",
        condition: "書き込みなし",
        compensation: "その他",
        compensation_note: "ノート1冊"
      }
    }, headers: auth_header(user), as: :json

    assert_response :created
    assert_equal "その他", response.parsed_body["compensation"]
    assert_equal "ノート1冊", response.parsed_body["compensation_note"]
  end

  test "rejects a cash listing without a price" do
    user = confirmed_user("tokyo@u-tokyo.ac.jp")

    assert_no_difference -> { Listing.count } do
      post listings_path, params: {
        listing: {
          title: "線形代数入門",
          course_name: "線形代数",
          condition: "書き込みなし",
          compensation: "現金"
        }
      }, headers: auth_header(user), as: :json
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body.dig("errors", "price_yen"), "is not a number"
  end

  test "rejects a missing token on create" do
    assert_no_difference -> { Listing.count } do
      post listings_path, params: {
        listing: {
          title: "線形代数入門",
          course_name: "線形代数",
          condition: "書き込みなし",
          compensation: "無料"
        }
      }, as: :json
    end

    assert_response :unauthorized
  end

  private

  def confirmed_user(email)
    User.create!(email: email, password: "password", confirmed_at: Time.current)
  end

  def create_listing(user, title:, created_at: Time.current)
    user.listings.create!(
      title: title,
      course_name: "線形代数",
      condition: "書き込みなし",
      compensation: "無料",
      created_at: created_at
    )
  end

  def auth_header(user)
    { "Authorization" => "Bearer #{user.generate_token_for(:login)}" }
  end
end
