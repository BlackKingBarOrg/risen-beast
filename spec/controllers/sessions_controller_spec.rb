require 'rails_helper'

RSpec.describe "Sessions", type: :request do
  let!(:site) { create(:site) }
  let!(:user) { create(:user, site: site) }

  describe "GET /login" do
    it "renders the login form" do
      get login_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /session" do
    context "with valid credentials" do
      it "logs in and redirects to root" do
        post session_path, params: { login: user.login, password: "test1234" }
        expect(response).to redirect_to("/")
        follow_redirect!
        expect(response).to have_http_status(:ok)
      end

      it "sets flash notice" do
        post session_path, params: { login: user.login, password: "test1234" }
        expect(flash[:notice]).to be_present
      end

      it "remembers me when requested" do
        post session_path, params: { login: user.login, password: "test1234", remember_me: "1" }
        expect(cookies[:auth_token]).to be_present
      end

      it "sets secure cookie attributes for remember_me token" do
        post session_path, params: { login: user.login, password: "test1234", remember_me: "1" }
        cookie_header = Array(response.headers["Set-Cookie"]).join("\n").downcase
        expect(cookie_header).to include("auth_token=")
        expect(cookie_header).to include("httponly")
        expect(cookie_header).to include("samesite=lax")
      end

      it "does not remember me when not requested" do
        post session_path, params: { login: user.login, password: "test1234", remember_me: "0" }
        expect(response).to redirect_to("/")
      end
    end

    context "with invalid credentials" do
      it "does not redirect" do
        post session_path, params: { login: user.login, password: "wrong" }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "shows error flash" do
        post session_path, params: { login: user.login, password: "wrong" }
        expect(flash[:error]).to be_present
      end
    end
  end

  describe "DELETE /session" do
    before do
      post session_path, params: { login: user.login, password: "test1234" }
    end

    it "logs out and redirects" do
      delete session_path
      expect(response).to redirect_to("/")
    end

    it "clears auth_token cookie" do
      delete session_path
      expect(cookies[:auth_token]).to be_blank
    end

    it "sets flash notice" do
      delete session_path
      expect(flash[:notice]).to be_present
    end
  end
end
