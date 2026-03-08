class ForumsController < ApplicationController
  before_action :admin_required, except: [:index, :show]

  def index
    session[:forums_page] = nil
    @forums = current_site.ordered_forums.visible_to(current_user)
  end

  def show
    @forum = current_site.forums.friendly.find(params[:id])
    raise ActiveRecord::RecordNotFound unless @forum.visible_to?(current_user)
    (session[:forums] ||= {})[@forum.id] = Time.now.utc
    (session[:forums_page] ||= Hash.new(1))[@forum.id] = current_page if current_page > 1
    @pagy, @topics = pagy(@forum.topics)
  end

  def new
    @forum = Forum.new
  end

  def edit
    @forum = current_site.forums.friendly.find(params[:id])
  end

  def create
    @forum = current_site.forums.build(forum_params)
    if @forum.save
      flash[:notice] = I18n.t("txt.forum_created", default: "Forum was successfully created.")
      redirect_to @forum
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @forum = current_site.forums.friendly.find(params[:id])
    if @forum.update(forum_params)
      flash[:notice] = I18n.t("txt.forum_updated", default: "Forum was successfully updated.")
      redirect_to @forum
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @forum = current_site.forums.friendly.find(params[:id])
    @forum.destroy
    redirect_to forums_path
  end

  private

  def forum_params
    params.expect(forum: [:name, :description, :state, :position])
  end
end
