class SitesController < ApplicationController
  before_action :admin_required

  def index
    @pagy, @sites = pagy(Site.order("host ASC"))
  end

  def show
    @site = Site.find(params[:id])
  end

  def new
    @site = Site.new(host: request.host)
  end

  def edit
    @site = Site.find(params[:id])
  end

  def create
    @site = Site.new(site_params)
    if @site.save
      flash[:notice] = "Site was successfully created."
      flash[:notice] += " Please create your account." unless logged_in?
      redirect_to logged_in? ? @site : signup_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @site = Site.find(params[:id])
    if @site.update(site_params)
      flash[:notice] = "Site was successfully updated."
      redirect_to @site
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @site = Site.find(params[:id])
    @site.destroy
    redirect_to sites_path
  end

  private

  def authorized?
    @site.nil? || @site.new_record?
  end

  def site_params
    params.expect(site: [:name, :host, :description, :tagline])
  end
end
