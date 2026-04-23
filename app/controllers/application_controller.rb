# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  before_action :set_current_user

  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  private

  def set_current_user
    @current_user_id = clerk_user_id
  end

  def require_auth
    redirect_to root_path, alert: "Please log in to vote." unless @current_user_id
  end

  def not_found
    respond_to do |format|
      format.html { redirect_to root_path, alert: "Event not found." }
      format.json { render json: { error: "Not found" }, status: :not_found }
    end
  end

  def clerk_user_id
    token = cookies[:__session] ||
            request.headers['Authorization']&.split(' ')&.last
    return nil if token.blank?

    client = Clerk::SDK.new(secret_key: ENV['CLERK_SECRET_KEY'])
    claims = client.verify_token(token)
    claims&.fetch('sub', nil)
  rescue => e
    Rails.logger.error("Clerk auth error: #{e.message}")
    nil
  end
end
