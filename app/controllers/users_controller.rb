class UsersController < ApplicationController
  skip_before_action :login_required
  before_action :admin_required, only: [:suspend, :unsuspend, :destroy, :purge, :edit, :make_admin]
  before_action :find_user, only: [:update, :show, :edit, :suspend, :unsuspend, :destroy, :purge]
  before_action :login_required, only: [:settings, :update]

  def index
    users_scope = admin? ? :all_users : :users
    @pagy, @users = if params[:q]
      pagy(current_site.send(users_scope).named_like(params[:q]))
    else
      pagy(current_site.send(users_scope))
    end
  end

  def new
    @user = User.new
  end

  def create
    cookies.delete :auth_token
    @user = current_site.all_users.build(user_params)
    @user.save if @user.valid?
    @user.register! if @user.valid? && @user.passive?
    if @user.persisted?
      redirect_back_or_default("/login")
      flash[:notice] = I18n.t("txt.activation_required",
        default: "Thanks for signing up! Please click the link in your email to activate your account")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def settings
    @user = current_user
    current_site
    render :edit
  end

  def edit
    @user = find_user
  end

  def update
    @user = admin? ? find_user : current_user
    respond_to do |format|
      if @user.update(user_params)
        flash[:notice] = "User account was successfully updated."
        format.html { redirect_to(settings_path) }
        format.xml { head :ok }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.xml { render xml: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  def activate
    self.current_user = params[:activation_code].blank? ? false : current_site.all_users.where(state: "pending", activation_code: params[:activation_code]).first
    if logged_in?
      current_user.activate!
      flash[:notice] = "Signup complete!"
    end
    redirect_back_or_default("/")
  end

  def suspend
    @user.suspend!
    flash[:notice] = "User was suspended."
    redirect_to users_path
  end

  def unsuspend
    @user.unsuspend!
    flash[:notice] = "User was unsuspended."
    redirect_to users_path
  end

  def destroy
    @user.soft_delete!
    redirect_to users_path
  end

  def purge
    @user.destroy
    redirect_to users_path
  end

  def make_admin
    @user = current_site.all_users.find(params[:id])
    @user.admin = (params.dig(:user, :admin) == "1")
    @user.save(validate: false)
    redirect_to @user
  end

  private

  def find_user
    @user = if admin?
      current_site.all_users.find(params[:id])
    elsif params[:id].to_s == current_user.id.to_s
      current_user
    else
      current_site.users.find(params[:id])
    end
  end

  def authorized?
    logged_in? && (admin? || params[:id].blank? || params[:id] == current_user.id.to_s)
  end

  def user_params
    params.expect(user: [:login, :email, :password, :password_confirmation, :bio, :display_name, :website])
  end
end
