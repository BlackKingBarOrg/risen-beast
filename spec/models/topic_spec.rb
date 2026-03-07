require 'rails_helper'

RSpec.describe Topic do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:other_forum) { create(:forum, :other, site: site) }
  let(:user) { create(:user, site: site) }

  it "updates forum_id for posts when topic forum is changed" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    topic.update!(forum: other_forum)
    expect(topic.posts.first.reload.forum).to eq(other_forum)
  end

  it "leaves other topic post forum_ids alone when updating forum" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    other_topic = create(:topic, forum: forum, user: user, site: site, title: "Other", body: "other body")
    other_post = other_topic.posts.first

    topic.update!(forum: other_forum)
    expect(other_post.reload.forum).to eq(forum)
  end

  [:title, :user_id, :forum_id].each do |attr|
    it "validates presence of #{attr}" do
      topic = build(:topic, forum: forum, user: user, site: site, body: "body")
      topic.send("#{attr}=", nil)
      expect(topic).not_to be_valid
      expect(topic.errors[attr]).not_to be_empty
    end
  end

  it "selects posts" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    expect(topic.posts.size).to eq(1)
  end

  it "creates unsticky topic by default" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "foo", sticky: nil)
    expect(topic).not_to be_new_record
    expect(topic).not_to be_sticky
  end

  it "recognizes '1' as sticky" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    expect(topic).not_to be_sticky
    topic.sticky = 1
    expect(topic).to be_sticky
  end

  it "#hit! increments hits counter" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    expect { topic.hit! }.to change { topic.reload.hits }.by(1)
  end

  it "knows paged? status" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    topic.posts_count = 0
    expect(topic).not_to be_paged
    topic.posts_count = Post::PER_PAGE + 5
    expect(topic).to be_paged
  end

  it "knows last page number based on posts count" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    { 0.0 => 1, 0.5 => 1, 1.0 => 1, 1.5 => 2 }.each do |multiplier, expected_last_page|
      topic.posts_count = (Post::PER_PAGE.to_f * multiplier).ceil
      expect(topic.last_page).to eq(expected_last_page)
    end
  end

  it "doesn't allow new posts for locked topics" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    topic.update_column(:locked, true)
    topic.reload
    post = topic.user.reply(topic, "booya")
    expect(post).to be_new_record
    expect(post.errors[:base]).to include("Topic is locked")
  end
end

RSpec.describe Topic, "being deleted" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site, body: "body") }

  it "deletes posts" do
    post = topic.posts.first
    topic.destroy
    expect { post.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end

  it "decrements Topic.count" do
    expect { topic.destroy }.to change { Topic.count }.by(-1)
  end

  it "decrements Post.count" do
    expect { topic.destroy }.to change { Post.count }.by(-1)
  end

  it "decrements cached forum topics_count" do
    expect { topic.destroy }.to change { forum.reload.topics_count }.by(-1)
  end

  it "decrements cached forum posts_count" do
    expect { topic.destroy }.to change { forum.reload.posts_count }.by(-1)
  end

  it "decrements cached site topics_count" do
    expect { topic.destroy }.to change { site.reload.topics_count }.by(-1)
  end

  it "decrements cached site posts_count" do
    expect { topic.destroy }.to change { site.reload.posts_count }.by(-1)
  end

  it "decrements cached user posts_count" do
    expect { topic.destroy }.to change { user.reload.posts_count }.by(-1)
  end
end

RSpec.describe Topic, "being moved to another forum" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:other_forum) { create(:forum, :other, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site, body: "body") }

  it "decrements old forum's cached topics_count" do
    expect {
      topic.update!(forum: other_forum)
    }.to change { forum.reload.topics.size }.by(-1)
  end

  it "decrements old forum's cached posts_count" do
    expect {
      topic.update!(forum: other_forum)
    }.to change { forum.reload.posts.size }.by(-1)
  end

  it "increments new forum's cached topics_count" do
    expect {
      topic.update!(forum: other_forum)
    }.to change { other_forum.reload.topics.size }.by(1)
  end

  it "increments new forum's cached posts_count" do
    expect {
      topic.update!(forum: other_forum)
    }.to change { other_forum.reload.posts.size }.by(1)
  end

  it "moves posts to new forum" do
    topic.posts.each { |p| expect(p.forum).to eq(forum) }
    topic.update!(forum: other_forum)
    topic.posts.each { |p| expect(p.reload.forum).to eq(other_forum) }
  end
end

RSpec.describe Topic, "#editable_by?" do
  let(:user) { instance_double(User, id: 1) }
  let(:forum) { instance_double(Forum) }
  let(:topic) { Topic.new }

  it "restricts user for other topic" do
    allow(user).to receive(:moderator_of?).and_return(false)
    expect(topic).not_to be_editable_by(user)
  end

  it "allows user who owns the topic" do
    topic.user_id = user.id
    allow(user).to receive(:moderator_of?).and_return(false)
    expect(topic).to be_editable_by(user)
  end

  it "allows moderator" do
    allow(topic).to receive(:forum).and_return(forum)
    allow(user).to receive(:moderator_of?).with(forum).and_return(true)
    expect(topic).to be_editable_by(user)
  end
end
