require 'rails_helper'

RSpec.describe "Sites", type: :request do
  let!(:site) { create(:site) }
  let!(:admin) { create(:user, :admin, site: site) }
  let!(:user) { create(:user, site: site) }

  def login_as(u)
    post session_path, params: { login: u.login, password: "test1234" }
  end

  describe "GET /sites (index)" do
    context "as admin" do
      before { login_as(admin) }

      it "renders the index" do
        get sites_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(site.name)
      end
    end

    context "as non-admin" do
      before { login_as(user) }

      it "denies access" do
        get sites_path
        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "GET /sites/:id (show)" do
    before { login_as(admin) }

    it "renders the site" do
      get site_path(site)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(site.name)
    end
  end

  describe "GET /sites/new" do
    before { login_as(admin) }

    it "renders the new site form" do
      get new_site_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /sites/:id/edit" do
    before { login_as(admin) }

    it "renders the edit form" do
      get edit_site_path(site)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /sites (create)" do
    before { login_as(admin) }

    context "with valid attributes" do
      it "creates a site" do
        expect {
          post sites_path, params: { site: { name: "New Site", host: "new.test.host" } }
        }.to change(Site, :count).by(1)
        new_site = Site.last
        expect(response).to redirect_to(site_path(new_site))
        expect(flash[:notice]).to be_present
      end
    end

    context "with invalid attributes" do
      it "re-renders new" do
        post sites_path, params: { site: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "PUT /sites/:id (update)" do
    before { login_as(admin) }

    context "with valid attributes" do
      it "updates the site" do
        put site_path(site), params: { site: { name: "Updated Site" } }
        expect(response).to redirect_to(site_path(site))
        expect(flash[:notice]).to be_present
        expect(site.reload.name).to eq("Updated Site")
      end
    end

    context "with invalid attributes" do
      it "re-renders edit" do
        put site_path(site), params: { site: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE /sites/:id (destroy)" do
    before { login_as(admin) }

    it "destroys the site and redirects" do
      site_to_delete = create(:site, :other)
      expect {
        delete site_path(site_to_delete)
      }.to change(Site, :count).by(-1)
      expect(response).to redirect_to(sites_path)
    end
  end
end
