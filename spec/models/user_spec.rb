require 'rails_helper'

RSpec.describe User do
  describe "being created" do
    let(:site) { create(:site) }

    def create_user(attrs = {})
      User.create({
        login: "quire",
        email: "quire@example.com",
        password: "test1234",
        password_confirmation: "test1234",
        site_id: attrs.key?(:site_id) ? attrs[:site_id] : site.id
      }.merge(attrs))
    end

    it "increments User.count" do
      expect { create_user }.to change(User, :count).by(1)
    end

    it "increments Site#users_count" do
      expect { create_user }.to change { site.reload.users_count }.by(1)
    end
  end

  describe "validations" do
    [:login, :password, :email, :site_id].each do |attr|
      it "requires #{attr}" do
        expect {
          user = User.new({
            login: "quire",
            email: "quire@example.com",
            password: "test1234",
            password_confirmation: "test1234",
            site_id: create(:site).id
          }.merge(attr => nil))
          user.save
          expect(user.errors[attr]).not_to be_empty
        }.not_to change(User, :count)
      end
    end
  end

  it "formats User#bio" do
    u = User.new(bio: "**foo**")
    expect(u.bio_html).to be_nil
    u.send(:format_attributes)
    expect(u.bio_html).to include("<strong>foo</strong>")
  end

  it "sets User#display_name from login if nil" do
    user = User.new(login: "foo")
    expect(user.display_name).to eq(user.login)
  end

  it "#seen! sets #last_seen_at" do
    user = create(:user)
    expect(user.last_seen_at).to be_nil
    user.seen!
    expect(user.last_seen_at).not_to be_nil
  end

  it "resets password" do
    user = create(:user)
    user.update(password: "newpassword", password_confirmation: "newpassword")
    expect(User.authenticate(user.login, "newpassword")).to eq(user)
  end

  it "does not rehash password" do
    user = create(:user)
    user.update(login: user.login.reverse)
    expect(User.authenticate(user.login, "test1234")).to eq(user)
  end

  it "authenticates user" do
    user = create(:user)
    expect(User.authenticate(user.login, "test1234")).to eq(user)
  end

  it "sets remember token" do
    user = create(:user)
    user.remember_me
    expect(user.remember_token).not_to be_nil
    expect(user.remember_token_expires_at).not_to be_nil
  end

  it "unsets remember token" do
    user = create(:user)
    user.remember_me
    expect(user.remember_token).not_to be_nil
    user.forget_me
    expect(user.remember_token).to be_nil
  end

  it "remembers me default two weeks" do
    user = create(:user)
    before = 2.weeks.from_now.utc
    user.remember_me
    after = 2.weeks.from_now.utc
    expect(user.remember_token).not_to be_nil
    expect(user.remember_token_expires_at).not_to be_nil
    expect(user.remember_token_expires_at).to be_between(before, after)
  end

  it "generates a non-deterministic remember token" do
    user = create(:user)
    expires_at = 2.weeks.from_now.utc.change(usec: 0)
    user.remember_me_until(expires_at)
    first_token = user.remember_token

    user.remember_me_until(expires_at)
    expect(user.remember_token).not_to eq(first_token)
  end

  it "rotates remember token on refresh" do
    user = create(:user)
    user.remember_me
    first_token = user.remember_token

    user.refresh_token
    expect(user.remember_token).not_to eq(first_token)
  end

  it "suspends user" do
    user = create(:user)
    user.suspend!
    expect(user).to be_suspended
  end

  it "does not authenticate suspended user" do
    user = create(:user, login: "quentin")
    user.suspend!
    expect(User.authenticate("quentin", "test1234")).to be_nil
  end

  it "unsuspends user" do
    user = create(:user, :suspended)
    user.unsuspend!
    expect(user).to be_active
  end

  it "soft deletes user" do
    user = create(:user)
    expect(user.deleted_at).to be_nil
    user.soft_delete!
    expect(user.deleted_at).not_to be_nil
    expect(user).to be_deleted
  end
end

RSpec.describe User, "being deleted" do
  it "decrements User.count" do
    user = create(:user)
    expect { user.destroy }.to change(User, :count).by(-1)
  end

  it "decrements Site#users_count" do
    user = create(:user)
    site = user.site
    expect { user.destroy }.to change { site.reload.users_count }.by(-1)
  end
end

RSpec.describe User, "with no created users" do
  def make_user(site, login, email)
    user = User.new(login: login, email: email, password: "test1234", password_confirmation: "test1234")
    user.site_id = site.id
    user.save!
    user
  end

  it "creates initial user as an admin" do
    site = Site.create!(name: "xfoo", host: "xsite1.com")
    user = make_user(site, "quire", "quire@example.com")
    expect(user).to be_admin
  end

  it "creates initial user as admin for each site" do
    site = Site.create!(name: "foo", host: "site1.com")

    user1 = make_user(site, "quire1", "quire@example1.com")
    expect(user1).to be_admin

    user2 = make_user(site, "quire2", "quire@example2.com")
    expect(user2).not_to be_admin

    site2 = Site.create!(name: "bar", host: "site2.com")
    user3 = make_user(site2, "quire3", "quire@example3.com")
    expect(user3).to be_admin
  end
end
