class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  before_action :set_current_user

  private

  def set_current_user
    @current_user_id = clerk_session&.user_id
  end

  def require_auth
    redirect_to root_path, alert: "Please log in to vote." unless @current_user_id
  end

  def clerk_session
    Clerk::SDK.new.sessions.verify_token(
      request.headers['Authorization']&.split(' ')&.last ||
      cookies[:__session]
    )
  rescue
    nil
  end
end
