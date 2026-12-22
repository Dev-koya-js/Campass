# frozen_string_literal: true

class Listing < ApplicationRecord
  CONDITIONS = [ "書き込みなし", "書き込みあり", "傷や汚れあり" ].freeze
  COMPENSATIONS = [ "現金", "無料", "学食1食", "ジュース1本" ].freeze
  CASH = "現金"

  belongs_to :user

  before_validation :clear_price_unless_cash

  validates :title, :course_name, presence: true
  validates :condition, inclusion: { in: CONDITIONS }
  validates :compensation, inclusion: { in: COMPENSATIONS }
  validates :price_yen, numericality: { only_integer: true, greater_than: 0 }, if: :cash?

  def cash?
    compensation == CASH
  end

  private

  def clear_price_unless_cash
    self.price_yen = nil unless cash?
  end
end
