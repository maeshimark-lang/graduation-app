class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
  before_action :prevent_private_page_caching
  helper_method :current_user

  private

  def prevent_private_page_caching
    response.headers["Cache-Control"] = "private, no-store"
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_login
    return if current_user

    redirect_to login_path, status: :see_other, alert: "保存するにはログインしてください。"
  end

  def sign_in(user)
    reset_session
    session[:user_id] = user.id
  end
end
