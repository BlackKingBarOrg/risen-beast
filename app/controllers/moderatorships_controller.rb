class ModeratorshipsController < ApplicationController
  before_action :login_required

  def create
    @moderatorship = Moderatorship.new(moderatorship_params)
    if @moderatorship.save
      flash[:notice] = "Moderatorship was successfully created."
    else
      flash[:error] = "Moderatorship could not be created: #{@moderatorship.errors.full_messages.to_sentence}" unless @moderatorship.forum_id.blank?
    end
    redirect_to @moderatorship.user
  end

  def destroy
    @moderatorship = Moderatorship.find(params[:id])
    @moderatorship.destroy
    redirect_to @moderatorship.user
  end

  private

  def moderatorship_params
    params.expect(moderatorship: [:user_id, :forum_id])
  end
end
