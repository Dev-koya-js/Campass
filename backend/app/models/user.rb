# frozen_string_literal: true

class User < ApplicationRecord
  # 学生メールが .ac.jp ではない大学。保存する識別子は、このドメインそのもの。
  # 同じ大学が .ac.jp も配っている場合、そちらの識別子とは分けたままにする。
  EXCEPTION_DOMAINS = %w[
    aoyama.jp
    chiba-u.jp
    jindai.jp
    keio.jp
    senshu-u.jp
    toyo.jp
    waseda.jp
    ynu.jp
  ].freeze

  CONFIRMATION_PERIOD = 24.hours
  LOGIN_PERIOD = 7.days

  has_secure_password
  has_many :listings, dependent: :destroy

  generates_token_for :login, expires_in: LOGIN_PERIOD do
    password_digest&.last(10)
  end

  before_validation :normalize_identity

  validates :email, presence: true,
                    uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validate :email_must_be_university_address

  def self.university_domain_for(email)
    domain = email.to_s.split("@", 2)[1]
    return if domain.blank?

    if domain.end_with?(".ac.jp")
      labels = domain.split(".")
      return if labels.any?(&:blank?) || labels.length < 3

      labels.last(3).join(".")
    else
      EXCEPTION_DOMAINS.find { |exception| domain == exception || domain.end_with?(".#{exception}") }
    end
  end

  def issue_confirmation_token
    self.confirmation_token = SecureRandom.urlsafe_base64(32)
    self.confirmation_sent_at = Time.current
  end

  def self.confirm_by_token(token)
    return if token.blank?

    user = find_by(confirmation_token: token)
    return unless user&.confirmation_active?

    user.update!(confirmed_at: Time.current, confirmation_token: nil)
    user
  end

  def confirmation_active?
    confirmation_sent_at.present? && Time.current < confirmation_sent_at + CONFIRMATION_PERIOD
  end

  def self.authenticate_by_email(email, password)
    user = find_by(email: normalize_email(email))
    authenticated = user&.authenticate(password)
    return authenticated if authenticated

    # 存在しないメールでもパスワード検証と同じ時間をかける。
    new(password: password) unless user
    nil
  end

  def self.normalize_email(email)
    email.to_s.strip.downcase.presence
  end

  def confirmed?
    confirmed_at.present?
  end

  private

  def normalize_identity
    self.email = self.class.normalize_email(email)
    self.university_domain = self.class.university_domain_for(email)
  end

  def email_must_be_university_address
    return if email.blank? || errors[:email].any?
    return if university_domain.present?

    errors.add(:email, :university)
  end
end
