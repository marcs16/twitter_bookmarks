# frozen_string_literal: true

require 'base64'

module Twitter
  class TokenRefresher
    TOKEN_URL = 'https://api.twitter.com/2/oauth2/token'.freeze
    EXPIRATION_LEEWAY = 1.minute

    def initialize(user)
      @user = user
    end

    def refresh_if_needed!
      return user unless refresh_required?

      refresh!
    end

    def refresh!
      response = RestClient::Request.execute(
        method: :post,
        url: TOKEN_URL,
        payload: URI.encode_www_form(
          grant_type: 'refresh_token',
          refresh_token: user.refresh_token,
          client_id: client_id
        ),
        headers: {
          content_type: 'application/x-www-form-urlencoded',
          accept: :json,
          authorization: basic_authorization
        }
      )

      payload = JSON.parse(response.body, symbolize_names: true)

      user.update!(
        token: payload.fetch(:access_token),
        refresh_token: payload[:refresh_token].presence || user.refresh_token,
        expires_at: Time.current + payload.fetch(:expires_in).to_i.seconds
      )

      user
    rescue RestClient::ExceptionWithResponse => e
      Rails.logger.error(
        "Twitter token refresh failed: status=#{e.http_code} body=#{e.response}"
      )
      raise
    end

    private

    attr_reader :user

    def refresh_required?
      user.refresh_token.present? &&
        user.expires_at.present? &&
        user.expires_at <= Time.current + EXPIRATION_LEEWAY
    end

    def client_id
      ENV.fetch('TWITTER_CLIENT_ID')
    end

    def client_secret
      ENV.fetch('TWITTER_CLIENT_SECRET')
    end

    def basic_authorization
      encoded = Base64.strict_encode64("#{client_id}:#{client_secret}")
      "Basic #{encoded}"
    end
  end
end
