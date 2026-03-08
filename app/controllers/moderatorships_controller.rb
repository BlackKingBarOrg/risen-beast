class ModeratorshipsController < ApplicationController
  before_action :admin_required
  before_action :find_moderatorship, only: :destroy

  def create
    attrs = moderatorship_params
    @user = current_site.all_users.find(attrs[:user_id])
    @moderatorship = @user.moderatorships.build
    @moderatorship.forum = current_site.forums.find(attrs[:forum_id]) if attrs[:forum_id].present?

    if @moderatorship.save
      flash[:notice] = "Moderatorship was successfully created."
    else
      flash[:error] = "Moderatorship could not be created: #{@moderatorship.errors.full_messages.to_sentence}" unless @moderatorship.forum_id.blank?
    end
    redirect_to @user
  end

  def destroy
    @user = @moderatorship.user
    @moderatorship.destroy
    redirect_to @user
  end

  private

  def find_moderatorship
    @moderatorship = Moderatorship.joins(:forum).where(forums: { site_id: current_site.id }).find(params[:id])
  end

  def moderatorship_params
    params.expect(moderatorship: [:user_id, :forum_id])
  end
end
