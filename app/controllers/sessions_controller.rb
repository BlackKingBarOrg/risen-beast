class SessionsController < ApplicationController
  skip_before_action :login_required

  def new
  end

  def create
    reset_session
    if @current_user = current_site.users.authenticate(params[:login]&.downcase, params[:password])
      successful_login
    else
      failed_login(I18n.t("txt.invalid_login", default: "Invalid login"))
    end
  end

  def destroy
    current_user.forget_me if logged_in?
    cookies.delete :auth_token
    reset_session
    flash[:notice] = I18n.t("txt.logged_out", default: "You have been logged out.")
    redirect_back_or_default("/")
  end

  private

  def successful_login
    flash[:notice] = I18n.t("txt.successful_login", default: "Logged in successfully")
    new_cookie_flag = (params[:remember_me] == "1")
    handle_remember_cookie!(new_cookie_flag)
    session[:user_id] = @current_user.id
    redirect_back_or_default("/")
  end

  def failed_login(message)
    @remember_me = params[:remember_me]
    flash[:error] = message
    render :new, status: :unprocessable_entity
  end
end
