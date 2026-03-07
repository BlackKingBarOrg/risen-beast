require 'rails_helper'

RSpec.describe Site do
  it "requires name" do
    site = build(:site, name: nil, host: "foo.bar")
    expect(site).not_to be_valid
    expect(site.errors[:name]).not_to be_empty
  end

  it "allows blank host" do
    Site.delete_all
    site = build(:site, host: "", name: "foo.bar")
    expect(site).to be_valid
  end

  it "validates uniqueness of host" do
    other_site = create(:site, :other)
    site = build(:site, host: other_site.host, name: "foo.bar")
    expect(site).not_to be_valid
    expect(site.errors[:host]).not_to be_empty
  end

  it "validates uniqueness of blank host" do
    create(:site, host: "", name: "Main")
    site = build(:site, host: "", name: "foo.bar")
    expect(site).not_to be_valid
    expect(site.errors[:host]).not_to be_empty
  end

  it "downcases set host" do
    s = Site.new
    s.host = "A"
    expect(s.host).to eq("a")
  end

  it "accepts nil host value" do
    s = Site.new
    s.host = nil
    expect(s.host).to eq("")
  end
end

RSpec.describe Site, "#find_by_host" do
  let!(:default_site) { create(:site, host: "", name: "Default") }
  let!(:other_site) { create(:site, :other) }

  it "finds site by host name" do
    expect(Site.find_by_host(other_site.host)).to eq(other_site)
  end

  it "strips host name" do
    expect(Site.find_by_host("    #{other_site.host}  ")).to eq(other_site)
  end

  it "downcases host name" do
    expect(Site.find_by_host("    #{other_site.host.upcase}  ")).to eq(other_site)
  end

  it "ignores 'www.' prefix" do
    expect(Site.find_by_host("www.#{other_site.host}  ")).to eq(other_site)
  end

  it "defaults to main site for no match" do
    expect(Site.find_by_host("#{other_site.host}www.")).to eq(default_site)
  end

  it "finds main site" do
    expect(Site.find_by_host("")).to eq(default_site)
  end
end

RSpec.describe Site, "#users" do
  let!(:site) { create(:site) }
  let!(:other_site) { create(:site, :other) }
  let!(:active_user) { create(:user, site: site, login: "activeuser", email: "active@example.com") }
  let!(:suspended_user) { create(:user, :suspended, site: site, login: "suspendeduser", email: "suspended@example.com") }
  let!(:other_user) { create(:user, site: other_site, login: "otheruser", email: "other@example.com") }

  it "finds only active users in the correct site" do
    expect(site.users.reload).to include(active_user)
    expect(site.users).not_to include(suspended_user)
    expect(site.users).not_to include(other_user)
  end

  it "finds all users" do
    expect(site.all_users.reload).to include(active_user)
    expect(site.all_users).to include(suspended_user)
    expect(site.all_users).not_to include(other_user)
  end
end
