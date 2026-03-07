require 'rails_helper'

RSpec.describe "Users", type: :request do
  let!(:site) { create(:site) }

  def login_as(user)
    post session_path, params: { login: user.login, password: "test1234" }
  end

  describe "GET /users" do
    let!(:user) { create(:user, site: site) }

    it "renders the index" do
      get users_path
      expect(response).to have_http_status(:ok)
    end

    it "supports search parameter" do
      create(:user, site: site, login: "bob-user", email: "bob@example.com", display_name: "Bob")
      get users_path, params: { q: "bob" }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Bob")
    end
  end

  describe "GET /signup" do
    it "renders the signup form" do
      get signup_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /users" do
    let(:valid_attrs) do
      { login: "quire", email: "quire@example.com",
        password: "monkey11", password_confirmation: "monkey11" }
    end

    it "creates a new user with valid attributes" do
      expect {
        post users_path, params: { user: valid_attrs }
      }.to change(User, :count).by(1)
      expect(response).to have_http_status(:redirect)
    end

    it "requires login" do
      expect {
        post users_path, params: { user: valid_attrs.merge(login: nil) }
      }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires password" do
      expect {
        post users_path, params: { user: valid_attrs.merge(password: nil) }
      }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires password confirmation" do
      expect {
        post users_path, params: { user: valid_attrs.merge(password_confirmation: "mismatch") }
      }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires email" do
      expect {
        post users_path, params: { user: valid_attrs.merge(email: nil) }
      }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /activate/:activation_code" do
    let!(:pending_user) { create(:user, :pending, site: site) }

    it "activates user with valid code" do
      get activate_path(pending_user.activation_code)
      expect(response).to redirect_to("/")
      expect(flash[:notice]).to be_present
      expect(pending_user.reload.state).to eq("active")
    end

    it "does not activate without valid code" do
      get activate_path("invalid_code")
      expect(flash[:notice]).to be_nil
    end
  end

  describe "GET /settings" do
    let!(:user) { create(:user, site: site) }

    it "redirects to login when not authenticated" do
      get settings_path
      expect(response).to redirect_to(new_session_path)
    end

    it "renders edit form when logged in" do
      login_as(user)
      get settings_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PUT /users/:id" do
    let!(:user) { create(:user, site: site) }

    before { login_as(user) }

    it "updates user profile fields" do
      put user_path(user), params: { user: { display_name: "New Name" } }
      expect(response).to redirect_to(settings_path)
      expect(user.reload.display_name).to eq("New Name")
    end

    it "updates bio" do
      put user_path(user), params: { user: { bio: "My bio" } }
      expect(response).to redirect_to(settings_path)
      expect(user.reload.bio).to eq("My bio")
    end

    it "re-renders edit on invalid update" do
      put user_path(user), params: { user: { email: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PUT /users/:id/make_admin" do
    let!(:admin) { create(:user, :admin, site: site) }
    let!(:user) { create(:user, site: site) }

    before { login_as(admin) }

    it "sets admin flag" do
      expect(user.admin?).to be false
      put make_admin_user_path(user), params: { user: { admin: "1" } }
      expect(user.reload.admin?).to be true
    end

    it "unsets admin flag" do
      user.update_column(:admin, true)
      put make_admin_user_path(user), params: { user: {} }
      expect(user.reload.admin?).to be false
    end
  end

  describe "PUT /users/:id/suspend" do
    let!(:admin) { create(:user, :admin, site: site) }
    let!(:user) { create(:user, site: site) }

    before { login_as(admin) }

    it "suspends the user" do
      put suspend_user_path(user)
      expect(user.reload.state).to eq("suspended")
      expect(response).to redirect_to(users_path)
    end
  end

  describe "PUT /users/:id/unsuspend" do
    let!(:admin) { create(:user, :admin, site: site) }
    let!(:user) { create(:user, :suspended, site: site) }

    before { login_as(admin) }

    it "unsuspends the user" do
      put unsuspend_user_path(user)
      expect(user.reload.state).to eq("active")
      expect(response).to redirect_to(users_path)
    end
  end

  describe "DELETE /users/:id/purge" do
    let!(:admin) { create(:user, :admin, site: site) }
    let!(:user) { create(:user, site: site) }

    before { login_as(admin) }

    it "destroys the user" do
      expect {
        delete purge_user_path(user)
      }.to change(User, :count).by(-1)
      expect(response).to redirect_to(users_path)
    end
  end
end
