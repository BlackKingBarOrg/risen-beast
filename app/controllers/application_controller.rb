class ApplicationController < ActionController::Base
  include Authentication
  include Pagy::Backend

  # allow_browser versions: :modern

  helper_method :current_page
  before_action :set_language
  before_action :login_required, only: [:new, :edit, :create, :update, :destroy]

  rescue_from Site::UndefinedError do |e|
    redirect_to new_site_path
  end

  def current_page
    @page ||= params[:page].blank? ? 1 : params[:page].to_i
  end

  private

  def set_language
    I18n.locale = :en
  end
end
