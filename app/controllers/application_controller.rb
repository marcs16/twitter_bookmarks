# frozen_string_literal: true

class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  before_action :check_login
  before_action :configure_permitted_parameters, if: :devise_controller?

  def require_user!
    return if current_user

    redirect_to root_path
  end

  def require_user_subscription!
    return if current_user.payment_processor.subscribed?

    redirect_to '/checkout'
  end

  protected

  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  end

  def check_login
    return unless current_user && request.path == '/'

    redirect_to bookmarks_path
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up) do |user_params|
      user_params.permit(
        :email,
        :password,
        :password_confirmation,
        :twitter_id,
        :nickname,
        :name,
        :token,
        :refresh_token,
        :expires_at
      )
    end

    devise_parameter_sanitizer.permit(:account_update) do |user_params|
      user_params.permit(
        :email,
        :password,
        :password_confirmation,
        :current_password,
        :nickname,
        :name
      )
    end
  end
end
