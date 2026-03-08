module Authentication
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :logged_in?, :current_site, :admin?, :moderator_of?
  end

  protected

  def current_site
    @current_site ||= Site.find_by_host(request.host.dup) or raise Site::UndefinedError
  end

  def logged_in?
    !!current_user
  end

  def current_user
    @current_user ||= (login_from_session || login_from_cookie) unless @current_user == false
  end

  def current_user=(new_user)
    session[:user_id] = new_user ? new_user.id : nil
    @current_user = new_user || false
  end

  def admin?
    logged_in? && current_user.admin?
  end

  def moderator_of?(record)
    return true if admin?
    return false unless logged_in?
    forum = record.respond_to?(:forum) ? record.forum : record
    current_user.moderator_of?(forum)
  end

  def authorized?(action = action_name, resource = nil)
    logged_in?
  end

  def login_required
    authorized? || access_denied
  end

  def admin_required
    admin? || access_denied
  end

  def access_denied
    respond_to do |format|
      format.html do
        store_location
        redirect_to new_session_path
      end
      format.any(:json, :xml) do
        request_http_basic_authentication "Web Password"
      end
    end
  end

  def store_location
    session[:return_to] = request.fullpath
  end

  def redirect_back_or_default(default)
    redirect_to(session[:return_to] || default)
    session[:return_to] = nil
  end

  private

  def login_from_session
    self.current_user = User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def login_from_cookie
    token = cookies[:auth_token]
    user = token && User.find_by(remember_token: token)
    if user && user.remember_token?
      self.current_user = user
      handle_remember_cookie!(false)
      self.current_user
    end
  end

  def logout_keeping_session!
    @current_user.forget_me if @current_user.is_a?(User)
    @current_user = false
    kill_remember_cookie!
    session[:user_id] = nil
  end

  def logout_killing_session!
    logout_keeping_session!
    reset_session
  end

  def valid_remember_cookie?
    return nil unless @current_user
    return false unless @current_user.remember_token? && cookies[:auth_token].present?

    ActiveSupport::SecurityUtils.secure_compare(cookies[:auth_token], @current_user.remember_token)
  end

  def handle_remember_cookie!(new_cookie_flag)
    return unless @current_user
    case
    when valid_remember_cookie? then @current_user.refresh_token
    when new_cookie_flag then @current_user.remember_me
    else @current_user.forget_me
    end
    send_remember_cookie!
  end

  def kill_remember_cookie!
    cookies.delete :auth_token
  end

  def send_remember_cookie!
    cookies["auth_token"] = {
      value: @current_user.remember_token,
      expires: @current_user.remember_token_expires_at,
      httponly: true,
      same_site: :lax,
      secure: Rails.env.production?
    }
  end
end
