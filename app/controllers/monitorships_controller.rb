class MonitorshipsController < ApplicationController
  before_action :login_required
  before_action :find_forum
  before_action :find_topic

  def create
    @monitorship = Monitorship.find_or_initialize_by(user_id: current_user.id, topic_id: @topic.id)
    @monitorship.update(active: true)
    respond_to do |format|
      format.html { redirect_to forum_topic_path(@forum, @topic) }
      format.turbo_stream
    end
  end

  def destroy
    Monitorship.where(user_id: current_user.id, topic_id: @topic.id).update_all(active: false)
    respond_to do |format|
      format.html { redirect_to forum_topic_path(@forum, @topic) }
      format.turbo_stream
    end
  end

  private

  def find_forum
    @forum = current_site.forums.friendly.find(params[:forum_id])
  end

  def find_topic
    @topic = @forum.topics.friendly.find(params[:topic_id])
  end
end
