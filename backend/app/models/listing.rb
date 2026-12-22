# frozen_string_literal: true

class Listing < ApplicationRecord
  CONDITIONS = [ "書き込みなし", "書き込みあり", "傷や汚れあり" ].freeze
  COMPENSATIONS = [ "現金", "無料", "学食", "ジュース", "その他" ].freeze
  CASH = "現金"
  OTHER = "その他"

  belongs_to :user

  before_validation :clear_unused_compensation_details
  before_validation :normalize_note

  validates :title, :course_name, presence: true
  validates :note, length: { maximum: 1000 }
  validates :condition, inclusion: { in: CONDITIONS }
  validates :compensation, inclusion: { in: COMPENSATIONS }
  validates :price_yen, numericality: { only_integer: true, greater_than: 0 }, if: :cash?
  validates :compensation_note, presence: true, if: :other?

  def cash?
    compensation == CASH
  end

  def other?
    compensation == OTHER
  end

  private

  def clear_unused_compensation_details
    self.price_yen = nil unless cash?
    self.compensation_note = compensation_note.to_s.strip.presence
    self.compensation_note = nil unless other?
  end

  def normalize_note
    self.note = note.to_s.strip.presence
  end
end
