class ModeratorshipsController < ApplicationController
  before_action :admin_required
  before_action :find_user, only: [:create]
  before_action :find_moderatorship, only: [:destroy]

  def create
    @moderatorship = Moderatorship.new(user: @user)
    forum_id = moderatorship_params[:forum_id]
    @moderatorship.forum = current_site.forums.find(forum_id) if forum_id.present?
    if @moderatorship.save
      flash[:notice] = "Moderatorship was successfully created."
    else
      flash[:error] = "Moderatorship could not be created: #{@moderatorship.errors.full_messages.to_sentence}" unless @moderatorship.forum_id.blank?
    end
    redirect_to @user
  end

  def destroy
    @moderatorship.destroy
    redirect_to @moderatorship.user
  end

  private

  def find_user
    @user = current_site.all_users.find(moderatorship_params[:user_id])
  end

  def find_moderatorship
    @moderatorship = Moderatorship.joins(:forum).where(forums: { site_id: current_site.id }).find(params[:id])
  end

  def moderatorship_params
    params.expect(moderatorship: [:user_id, :forum_id])
  end
end
