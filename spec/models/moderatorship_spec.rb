require 'rails_helper'

RSpec.describe Moderatorship do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:other_forum) { create(:forum, :other, site: site) }
  let(:user) { create(:user, site: site) }
  let(:other_user) { create(:user, site: site, login: "other-user", email: "other@example.com") }

  it "adds user/forum relation" do
    expect(other_forum.moderators).to eq([])
    expect {
      other_forum.moderators << user
    }.to change { Moderatorship.count }.by(1)
    expect(other_forum.moderators.reload).to eq([user])
  end

  %w[user forum].each do |attr|
    it "requires #{attr}" do
      mod = Moderatorship.new(user: user, forum: forum)
      mod.send("#{attr}=", nil)
      expect(mod).not_to be_valid
      expect(mod.errors["#{attr}_id".to_sym]).not_to be_empty
    end
  end

  it "doesn't add duplicate relation" do
    create(:moderatorship, user: user, forum: forum)
    expect {
      forum.moderators << user
    }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "doesn't add relation for user and forum in different sites" do
    other_site = create(:site, :other)
    other_site_forum = create(:forum, site: other_site, name: "Other Site Forum")
    expect {
      other_site_forum.moderators << user
    }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "is cleaned up after a forum is deleted" do
    moderatorship = create(:moderatorship, user: user, forum: forum)
    forum.destroy
    expect { moderatorship.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end

  it "is cleaned up after a user is deleted" do
    moderatorship = create(:moderatorship, user: user, forum: forum)
    user.destroy
    expect { moderatorship.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end
end

RSpec.describe Forum, "#moderators" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:other_forum) { create(:forum, :other, site: site) }
  let(:user) { create(:user, site: site) }
  let(:other_user) { create(:user, site: site, login: "other-user", email: "other@example.com") }

  before do
    create(:moderatorship, user: user, forum: forum)
    create(:moderatorship, user: other_user, forum: forum)
    create(:moderatorship, user: user, forum: other_forum)
  end

  it "finds moderators for forum" do
    expect(forum.moderators.sort_by(&:login)).to eq([user, other_user].sort_by(&:login))
    expect(other_forum.moderators).to eq([user])
  end
end

RSpec.describe User, "#forums" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:other_forum) { create(:forum, :other, site: site) }
  let(:user) { create(:user, site: site) }
  let(:other_user) { create(:user, site: site, login: "other-user", email: "other@example.com") }

  before do
    create(:moderatorship, user: user, forum: forum)
    create(:moderatorship, user: other_user, forum: forum)
    create(:moderatorship, user: user, forum: other_forum)
  end

  it "finds forums for users" do
    expect(user.forums.sort_by(&:name)).to eq([forum, other_forum].sort_by(&:name))
    expect(other_user.forums).to eq([forum])
  end
end
