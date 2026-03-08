require 'rails_helper'

RSpec.describe "Posts", type: :request do
  let!(:site) { create(:site) }
  let!(:admin) { create(:user, :admin, site: site) }
  let!(:user) { create(:user, site: site) }
  let!(:forum) { create(:forum, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }
  let!(:existing_post) { topic.posts.first || create(:post, topic: topic, forum: forum, user: user, site: site) }
  let!(:other_site) { create(:site, :other) }
  let!(:other_site_user) { create(:user, site: other_site, login: "other-site-user", email: "other-site-user@example.com") }
  let!(:other_site_forum) { create(:forum, site: other_site, name: "Other Site Forum") }
  let!(:other_site_topic) do
    create(:topic, forum: other_site_forum, user: other_site_user, site: other_site, title: "Tenant B Topic", body: "cross-tenant-secret")
  end
  let!(:other_site_post) do
    create(:post, topic: other_site_topic, forum: other_site_forum, user: other_site_user, site: other_site, body: "Other Site Secret Post")
  end

  def login_as(u)
    post session_path, params: { login: u.login, password: "test1234" }
  end

  describe "GET /forums/:forum_id/topics/:topic_id/posts (index within topic)" do
    it "renders the posts index" do
      login_as(user)
      get forum_topic_posts_path(forum, topic)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /forums/:forum_id/posts (index within forum)" do
    it "renders the posts index for a forum" do
      login_as(user)
      get forum_posts_path(forum)
      expect(response).to have_http_status(:ok)
    end

    it "returns not found for a forum in another site" do
      login_as(user)
      get forum_posts_path(other_site_forum)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /posts (global index)" do
    it "renders the global posts index" do
      get posts_path
      expect(response).to have_http_status(:ok)
    end

    it "supports search" do
      get posts_path, params: { q: "initial" }
      expect(response).to have_http_status(:ok)
    end

    it "does not include posts from another site" do
      get posts_path
      expect(response.body).not_to include("Other Site Secret Post")
      expect(response.body).not_to include("Tenant B Topic")
    end

    it "does not return another site's posts in search" do
      get posts_path, params: { q: "cross-tenant-secret" }
      expect(response.body).not_to include("Tenant B Topic")
    end
  end

  describe "GET /users/:user_id/posts (index for user)" do
    it "renders posts for a specific user" do
      get user_posts_path(user)
      expect(response).to have_http_status(:ok)
    end

    it "returns not found for a user in another site" do
      get user_posts_path(other_site_user)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /forums/:forum_id/topics/:topic_id/posts/:id (show)" do
    it "redirects to topic in HTML format" do
      login_as(user)
      get forum_topic_post_path(forum, topic, existing_post)
      expect(response).to redirect_to(forum_topic_path(forum, topic))
    end
  end

  describe "GET /forums/:forum_id/topics/:topic_id/posts/:id/edit" do
    it "redirects to login when not authenticated" do
      get edit_forum_topic_post_path(forum, topic, existing_post)
      expect(response).to redirect_to(new_session_path)
    end

    it "renders form for post owner" do
      login_as(user)
      get edit_forum_topic_post_path(forum, topic, existing_post)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /forums/:forum_id/topics/:topic_id/posts (create)" do
    before { login_as(user) }

    context "with valid body" do
      it "creates a post and redirects" do
        expect {
          post forum_topic_posts_path(forum, topic), params: { post: { body: "A new reply" } }
        }.to change(Post, :count).by(1)
        new_post = Post.last
        expect(response).to redirect_to(forum_topic_post_path(forum, topic, new_post, anchor: "post_#{new_post.id}"))
        expect(flash[:notice]).to be_present
      end
    end

    context "with empty body" do
      it "redirects back to topic" do
        post forum_topic_posts_path(forum, topic), params: { post: { body: "" } }
        expect(response).to redirect_to(forum_topic_path(forum, topic))
      end
    end

    context "for another site's topic" do
      it "returns not found and does not create a post" do
        expect {
          post forum_topic_posts_path(other_site_forum, other_site_topic), params: { post: { body: "Should not create" } }
        }.not_to change(Post, :count)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "PUT /forums/:forum_id/topics/:topic_id/posts/:id (update)" do
    before { login_as(user) }

    context "with valid body" do
      it "updates the post" do
        put forum_topic_post_path(forum, topic, existing_post), params: { post: { body: "Updated body" } }
        expect(response).to have_http_status(:redirect)
        expect(flash[:notice]).to be_present
        expect(existing_post.reload.body).to eq("Updated body")
      end
    end

    context "with empty body" do
      it "re-renders edit" do
        put forum_topic_post_path(forum, topic, existing_post), params: { post: { body: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE /forums/:forum_id/topics/:topic_id/posts/:id (destroy)" do
    it "redirects to login when not authenticated" do
      delete forum_topic_post_path(forum, topic, existing_post)
      expect(response).to redirect_to(new_session_path)
    end

    it "destroys the post and redirects for post owner" do
      login_as(user)
      expect {
        delete forum_topic_post_path(forum, topic, existing_post)
      }.to change(Post, :count).by(-1)
      expect(response).to redirect_to(forum_topic_path(forum, topic))
    end

    it "destroys the post for admin" do
      login_as(admin)
      expect {
        delete forum_topic_post_path(forum, topic, existing_post)
      }.to change(Post, :count).by(-1)
      expect(response).to redirect_to(forum_topic_path(forum, topic))
    end
  end
end
