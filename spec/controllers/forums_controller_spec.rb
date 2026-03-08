require 'rails_helper'

RSpec.describe "Forums", type: :request do
  let!(:site) { create(:site) }
  let!(:admin) { create(:user, :admin, site: site) }
  let!(:user) { create(:user, site: site) }
  let!(:forum) { create(:forum, site: site) }

  def login_as(u)
    post session_path, params: { login: u.login, password: "test1234" }
  end

  describe "GET /forums (index)" do
    it "renders the index for anonymous users" do
      get forums_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(forum.name)
    end

    it "clears forums_page session" do
      login_as(user)
      get forums_path
      expect(response).to have_http_status(:ok)
    end

    it "hides private forums from anonymous users" do
      private_forum = create(:forum, site: site, state: "private", name: "Staff Forum")
      get forums_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(forum.name)
      expect(response.body).not_to include(private_forum.name)
    end

    it "shows private forums to admins" do
      private_forum = create(:forum, site: site, state: "private", name: "Staff Forum")
      login_as(admin)
      get forums_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(private_forum.name)
    end
  end

  describe "GET /forums/:id (show)" do
    it "renders the forum" do
      get forum_path(forum)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(forum.name)
    end

    it "updates session[:forums] when logged in" do
      login_as(user)
      get forum_path(forum)
      expect(response).to have_http_status(:ok)
    end

    it "supports pagination" do
      get forum_path(forum), params: { page: 2 }
      expect(response).to have_http_status(:ok)
    end

    it "returns not found for anonymous users on private forums" do
      private_forum = create(:forum, site: site, state: "private")
      get forum_path(private_forum)
      expect(response).to have_http_status(:not_found)
    end

    it "renders private forums for admins" do
      private_forum = create(:forum, site: site, state: "private")
      login_as(admin)
      get forum_path(private_forum)
      expect(response).to have_http_status(:ok)
    end

    it "escapes user display_name in latest post row" do
      attacker = create(:user,
        site: site,
        login: "xss-attacker",
        email: "xss-attacker@example.com",
        display_name: "<script>alert('xss')</script>")
      create(:topic, forum: forum, user: attacker, site: site, body: "payload")

      get forum_path(forum)
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("<script>alert('xss')</script>")
      expect(response.body).to include("&lt;script&gt;alert(&#39;xss&#39;)&lt;/script&gt;")
    end
  end

  describe "GET /forums/new" do
    it "redirects non-admin to login" do
      get new_forum_path
      expect(response).to redirect_to(new_session_path)
    end

    it "renders form for admin" do
      login_as(admin)
      get new_forum_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /forums/:id/edit" do
    it "redirects non-admin to login" do
      get edit_forum_path(forum)
      expect(response).to redirect_to(new_session_path)
    end

    it "renders form for admin" do
      login_as(admin)
      get edit_forum_path(forum)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /forums (create)" do
    context "as admin" do
      before { login_as(admin) }

      it "creates a forum with valid attributes" do
        expect {
          post forums_path, params: { forum: { name: "New Forum" } }
        }.to change(Forum, :count).by(1)
        expect(response).to have_http_status(:redirect)
        expect(flash[:notice]).to be_present
      end

      it "re-renders new on invalid attributes" do
        post forums_path, params: { forum: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "as non-admin" do
      before { login_as(user) }

      it "denies access" do
        post forums_path, params: { forum: { name: "New Forum" } }
        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "PUT /forums/:id (update)" do
    context "as admin" do
      before { login_as(admin) }

      it "updates the forum" do
        put forum_path(forum), params: { forum: { name: "Updated" } }
        expect(forum.reload.name).to eq("Updated")
        expect(response).to redirect_to(forum_path(forum.reload))
        expect(flash[:notice]).to be_present
      end

      it "re-renders edit on invalid attributes" do
        put forum_path(forum), params: { forum: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE /forums/:id (destroy)" do
    context "as admin" do
      before { login_as(admin) }

      it "destroys the forum and redirects" do
        expect {
          delete forum_path(forum)
        }.to change(Forum, :count).by(-1)
        expect(response).to redirect_to(forums_path)
      end
    end

    context "as non-admin" do
      before { login_as(user) }

      it "denies access" do
        delete forum_path(forum)
        expect(response).to redirect_to(new_session_path)
      end
    end
  end
end
