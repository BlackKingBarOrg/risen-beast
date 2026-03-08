class TopicsController < ApplicationController
  before_action :find_forum
  before_action :find_topic, only: [:show, :edit, :update, :destroy]
  before_action :ensure_topic_editable, only: [:edit, :update, :destroy]

  def index
    respond_to do |format|
      format.html { redirect_to forum_path(@forum) }
      format.xml do
        @pagy, @topics = pagy(@forum.topics)
        render xml: @topics
      end
    end
  end

  def show
    respond_to do |format|
      format.html do
        if logged_in?
          current_user.seen!
          (session[:topics] ||= {})[@topic.id] = Time.now.utc
        end
        @topic.hit! unless logged_in? && @topic.user_id == current_user.id
        @pagy, @posts = pagy(@topic.posts)
        @post = Post.new
      end
      format.xml { render xml: @topic }
    end
  end

  def new
    @topic = Topic.new
  end

  def edit
  end

  def create
    @topic = current_user.post(@forum, topic_params.to_h)
    if @topic.new_record?
      render :new, status: :unprocessable_entity
    else
      flash[:notice] = "Topic was successfully created."
      redirect_to forum_topic_path(@forum, @topic)
    end
  end

  def update
    current_user.revise(@topic, topic_params.to_h.symbolize_keys)
    if @topic.errors.empty?
      flash[:notice] = "Topic was successfully updated."
      redirect_to forum_topic_path(@forum, @topic)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @topic.destroy
    redirect_to @forum
  end

  private

  def find_forum
    @forum = current_site.forums.friendly.find(params[:forum_id])
  end

  def find_topic
    @topic = @forum.topics.friendly.find(params[:id])
  end

  def topic_params
    params.expect(topic: [:title, :body, :sticky, :locked])
  end

  def ensure_topic_editable
    raise ActiveRecord::RecordNotFound unless @topic.editable_by?(current_user)
  end
end
