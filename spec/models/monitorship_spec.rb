require 'rails_helper'

RSpec.describe User, "(monitorships)" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site, body: "body") }
  let!(:other_topic) { create(:topic, forum: forum, user: user, site: site, title: "Other Topic", body: "other") }

  before do
    create(:monitorship, user: user, topic: topic)
  end

  it "selects monitored topics" do
    expect(user.monitored_topics).to eq([topic])
  end
end

RSpec.describe Topic, "(monitorships)" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site, body: "body") }
  let!(:other_topic) { create(:topic, forum: forum, user: user, site: site, title: "Other Topic", body: "other") }

  before do
    create(:monitorship, user: user, topic: topic)
  end

  it "selects monitoring users" do
    expect(topic.monitoring_users).to eq([user])
    expect(other_topic.monitoring_users).to eq([])
  end
end

RSpec.describe Monitorship do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:other_forum) { create(:forum, :other, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site, body: "body") }
  let!(:other_topic) { create(:topic, forum: forum, user: user, site: site, title: "Other Topic", body: "other") }
  let!(:other_forum_topic) { create(:topic, forum: other_forum, user: user, site: site, title: "Other Forum Topic", body: "other forum") }

  before do
    create(:monitorship, user: user, topic: topic)
    create(:monitorship, :inactive, user: user, topic: other_topic)
  end

  it "adds user/topic relation" do
    expect(other_forum_topic.monitoring_users).to eq([])
    expect {
      other_forum_topic.monitoring_users << user
    }.to change { Monitorship.count }.by(1)
    expect(other_forum_topic.monitoring_users.reload).to eq([user])
  end

  it "reactivates inactive monitorship instead of creating duplicate" do
    expect(other_topic.monitoring_users).to eq([])
    expect {
      m = Monitorship.find_or_initialize_by(user_id: user.id, topic_id: other_topic.id)
      m.update!(active: true)
    }.not_to change { Monitorship.count }
    expect(other_topic.monitoring_users.reload).to eq([user])
  end

  %w[user_id topic_id].each do |attr|
    it "requires #{attr}" do
      mod = Monitorship.new(user: user, topic: topic)
      mod.send("#{attr}=", nil)
      expect(mod).not_to be_valid
      expect(mod.errors[attr.to_sym]).not_to be_empty
    end
  end

  it "doesn't add duplicate relation" do
    expect {
      topic.monitoring_users << user
    }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "is cleaned up after a topic is deleted" do
    monitorship = Monitorship.find_by!(user: user, topic: topic)
    topic.destroy
    expect { monitorship.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end

  it "is cleaned up after a user is deleted" do
    monitorship = Monitorship.find_by!(user: user, topic: topic)
    user.destroy
    expect { monitorship.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end
end
