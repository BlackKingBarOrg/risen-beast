require 'rails_helper'

RSpec.describe "Moderatorships", type: :request do
  let!(:site) { create(:site) }
  let!(:admin) { create(:user, :admin, site: site) }
  let!(:user) { create(:user, site: site) }
  let!(:forum) { create(:forum, site: site) }

  def login_as(u)
    post session_path, params: { login: u.login, password: "test1234" }
  end

  describe "POST /moderatorships (create)" do
    before { login_as(admin) }

    context "with valid attributes" do
      it "creates a moderatorship" do
        expect {
          post moderatorships_path, params: { moderatorship: { user_id: user.id, forum_id: forum.id } }
        }.to change(Moderatorship, :count).by(1)
        expect(response).to redirect_to(user_path(user))
        expect(flash[:notice]).to be_present
      end
    end

    context "with missing forum_id" do
      it "redirects back to user without creating" do
        expect {
          post moderatorships_path, params: { moderatorship: { user_id: user.id, forum_id: "" } }
        }.not_to change(Moderatorship, :count)
        expect(response).to redirect_to(user_path(user))
      end
    end

    context "with duplicate moderatorship" do
      let!(:existing) { create(:moderatorship, user: user, forum: forum) }

      it "does not create a duplicate" do
        expect {
          post moderatorships_path, params: { moderatorship: { user_id: user.id, forum_id: forum.id } }
        }.not_to change(Moderatorship, :count)
        expect(response).to redirect_to(user_path(user))
      end
    end
  end

  describe "DELETE /moderatorships/:id (destroy)" do
    let!(:moderatorship) { create(:moderatorship, user: user, forum: forum) }

    before { login_as(admin) }

    it "destroys the moderatorship and redirects" do
      expect {
        delete moderatorship_path(moderatorship)
      }.to change(Moderatorship, :count).by(-1)
      expect(response).to redirect_to(user_path(user))
    end
  end
end
