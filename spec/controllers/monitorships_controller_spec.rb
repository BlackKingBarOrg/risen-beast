require "rails_helper"

RSpec.describe "Monitorships", type: :request do
  let!(:site) { create(:site) }
  let!(:user) { create(:user, site: site) }
  let!(:forum) { create(:forum, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }
  let!(:other_site) { create(:site, :other) }
  let!(:other_user) { create(:user, site: other_site) }
  let!(:other_forum) { create(:forum, site: other_site) }
  let!(:other_topic) { create(:topic, forum: other_forum, user: other_user, site: other_site) }

  def login_as(u)
    post session_path, params: { login: u.login, password: "test1234" }
  end

  describe "POST /forums/:forum_id/topics/:topic_id/monitorship" do
    it "creates a monitorship for the current user" do
      login_as(user)
      expect {
        post forum_topic_monitorship_path(forum, topic)
      }.to change(Monitorship, :count).by(1)
      expect(response).to redirect_to(forum_topic_path(forum, topic))
      expect(Monitorship.last.active).to be(true)
    end

    it "returns not found for cross-site topic" do
      login_as(user)
      post forum_topic_monitorship_path(other_forum, other_topic)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /forums/:forum_id/topics/:topic_id/monitorship" do
    let!(:monitorship) { create(:monitorship, user: user, topic: topic, active: true) }

    it "marks monitorship inactive" do
      login_as(user)
      delete forum_topic_monitorship_path(forum, topic)
      expect(response).to redirect_to(forum_topic_path(forum, topic))
      expect(monitorship.reload.active).to be(false)
    end
  end
end
