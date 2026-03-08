class PostsController < ApplicationController
  include ActionView::RecordIdentifier
  before_action :find_parents
  before_action :find_post, only: [:edit, :update, :destroy]

  def index
    posts_scope = (@parent ? @parent.posts : current_site.posts)
    posts_scope = Post.search(params[:q], scope: current_site.posts) if params[:q].present? && !@parent
    @pagy, @posts = pagy(posts_scope.order("posts.created_at DESC"))
    @users = @user ? { @user.id => @user } : User.index_from(@posts)
    respond_to do |format|
      format.html
      format.atom
      format.xml { render xml: @posts }
    end
  end

  def show
    respond_to do |format|
      format.html { redirect_to forum_topic_path(@forum, @topic) }
      format.xml do
        find_post
        render xml: @post
      end
    end
  end

  def edit
  end

  def create
    @post = current_user.reply(@topic, params[:post][:body])
    if @post.new_record?
      redirect_to forum_topic_path(@forum, @topic)
    else
      flash[:notice] = "Post was successfully created."
      redirect_to forum_topic_post_path(@forum, @topic, @post, anchor: dom_id(@post))
    end
  end

  def update
    if @post.update(post_params)
      flash[:notice] = "Post was successfully updated."
      redirect_to forum_topic_path(@forum, @topic, anchor: dom_id(@post))
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy
    redirect_to forum_topic_path(@forum, @topic)
  end

  def monitored
    @user = current_site.all_users.find(params[:user_id])
    monitored_topic_ids = current_site.topics.where(id: @user.monitored_topics.select(:id))
    @pagy, @posts = pagy(current_site.posts.where(topic_id: monitored_topic_ids).order("posts.created_at DESC"))
    @users = User.index_from(@posts)
    respond_to do |format|
      format.html { render :index }
      format.atom { render :index }
    end
  end

  private

  def find_parents
    if params[:user_id]
      @parent = @user = current_site.all_users.find(params[:user_id])
    elsif params[:forum_id]
      @parent = @forum = current_site.forums.friendly.find(params[:forum_id])
      @parent = @topic = @forum.topics.friendly.find(params[:topic_id]) if params[:topic_id]
    end
  end

  def find_post
    post = @topic.posts.find(params[:id])
    if post.user == current_user || current_user.admin?
      @post = post
    else
      raise ActiveRecord::RecordNotFound
    end
  end

  def post_params
    params.expect(post: [:body])
  end
end
