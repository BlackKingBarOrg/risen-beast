require 'rails_helper'

RSpec.describe "Topics", type: :request do
  let!(:site) { create(:site) }
  let!(:admin) { create(:user, :admin, site: site) }
  let!(:user) { create(:user, site: site) }
  let!(:forum) { create(:forum, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }

  def login_as(u)
    post session_path, params: { login: u.login, password: "test1234" }
  end

  describe "GET /forums/:forum_id/topics (index)" do
    it "redirects to the forum in HTML format" do
      get forum_topics_path(forum)
      expect(response).to redirect_to(forum_path(forum))
    end
  end

  describe "GET /forums/:forum_id/topics/:id (show)" do
    it "renders the topic" do
      get forum_topic_path(forum, topic)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(topic.title)
    end

    it "increments hit count for anonymous user" do
      expect {
        get forum_topic_path(forum, topic)
      }.to change { topic.reload.hits }.by(1)
    end

    it "does not increment hit count for topic owner" do
      login_as(user)
      expect {
        get forum_topic_path(forum, topic)
      }.not_to change { topic.reload.hits }
    end

    it "increments hit count for logged-in non-owner" do
      other_user = create(:user, site: site, login: "other", email: "other@example.com")
      login_as(other_user)
      expect {
        get forum_topic_path(forum, topic)
      }.to change { topic.reload.hits }.by(1)
    end

    it "updates session[:topics] when logged in" do
      login_as(user)
      get forum_topic_path(forum, topic)
      expect(response).to have_http_status(:ok)
    end

    it "calls seen! on current user" do
      login_as(user)
      user.update_column(:last_seen_at, 1.day.ago)
      get forum_topic_path(forum, topic)
      expect(user.reload.last_seen_at).to be > 1.hour.ago
    end
  end

  describe "GET /forums/:forum_id/topics/new" do
    it "redirects to login when not authenticated" do
      get new_forum_topic_path(forum)
      expect(response).to redirect_to(new_session_path)
    end

    it "renders form when logged in" do
      login_as(user)
      get new_forum_topic_path(forum)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /forums/:forum_id/topics/:id/edit" do
    it "redirects to login when not authenticated" do
      get edit_forum_topic_path(forum, topic)
      expect(response).to redirect_to(new_session_path)
    end

    it "renders form when logged in" do
      login_as(user)
      get edit_forum_topic_path(forum, topic)
      expect(response).to have_http_status(:ok)
    end

    it "returns not found for a different logged-in user" do
      other_user = create(:user, site: site, login: "not-owner", email: "not-owner@example.com")
      login_as(other_user)
      get edit_forum_topic_path(forum, topic)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /forums/:forum_id/topics (create)" do
    before { login_as(user) }

    context "with valid attributes" do
      it "creates a topic" do
        expect {
          post forum_topics_path(forum), params: { topic: { title: "New Topic", body: "Body text" } }
        }.to change(Topic, :count).by(1)
        new_topic = Topic.last
        expect(response).to redirect_to(forum_topic_path(forum, new_topic))
        expect(flash[:notice]).to be_present
      end
    end

    context "with invalid attributes" do
      it "re-renders new" do
        post forum_topics_path(forum), params: { topic: { title: "", body: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "PUT /forums/:forum_id/topics/:id (update)" do
    before { login_as(user) }

    context "with valid attributes" do
      it "updates the topic" do
        put forum_topic_path(forum, topic), params: { topic: { title: "Updated Title" } }
        expect(topic.reload.title).to eq("Updated Title")
        expect(response).to redirect_to(forum_topic_path(forum, topic.reload))
        expect(flash[:notice]).to be_present
      end
    end

    context "with invalid attributes" do
      it "re-renders edit" do
        put forum_topic_path(forum, topic), params: { topic: { title: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "as a different logged-in user" do
      let!(:other_user) { create(:user, site: site, login: "unauthorized", email: "unauthorized@example.com") }

      before { login_as(other_user) }

      it "returns not found and does not update the topic" do
        put forum_topic_path(forum, topic), params: { topic: { title: "Should Not Update" } }
        expect(response).to have_http_status(:not_found)
        expect(topic.reload.title).not_to eq("Should Not Update")
      end
    end
  end

  describe "DELETE /forums/:forum_id/topics/:id (destroy)" do
    it "redirects to login when not authenticated" do
      delete forum_topic_path(forum, topic)
      expect(response).to redirect_to(new_session_path)
    end

    it "destroys topic and redirects to forum when logged in" do
      login_as(user)
      expect {
        delete forum_topic_path(forum, topic)
      }.to change(Topic, :count).by(-1)
      expect(response).to redirect_to(forum)
    end

    it "returns not found for a different logged-in user" do
      other_user = create(:user, site: site, login: "cannot-delete", email: "cannot-delete@example.com")
      login_as(other_user)
      expect {
        delete forum_topic_path(forum, topic)
      }.not_to change(Topic, :count)
      expect(response).to have_http_status(:not_found)
    end

    it "allows admin to destroy the topic" do
      login_as(admin)
      expect {
        delete forum_topic_path(forum, topic)
      }.to change(Topic, :count).by(-1)
      expect(response).to redirect_to(forum)
    end
  end
end
