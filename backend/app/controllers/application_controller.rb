# frozen_string_literal: true

class ApplicationController < ActionController::API
  private

  def current_user
    return if bearer_token.blank?

    User.find_by_token_for(:login, bearer_token)
  end

  def bearer_token
    request.authorization.to_s[/\ABearer (.+)\z/, 1]
  end
end
