require 'rails_helper'

RSpec.describe Post do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }

  it "finds topic" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    post = topic.posts.first
    expect(post.topic).to eq(topic)
  end

  it "requires body" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    p = topic.posts.build(body: nil, user: user, forum: forum, site: site)
    expect(p).not_to be_valid
    expect(p.errors[:body]).not_to be_empty
  end

  it "formats body html as markdown and sanitizes unsafe tags" do
    p = Post.new(body: "**bar**\n\n<script>alert('xss')</script>")
    expect(p.body_html).to be_nil
    p.send(:format_attributes)
    expect(p.body_html).to include("<strong>bar</strong>")
    expect(p.body_html).not_to include("<script")
  end
end

RSpec.describe Post, "being deleted" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site, body: "body") }

  before do
    # Create a second post so deleting the first doesn't destroy the topic
    @second_post = user.reply(topic, "second")
    @first_post = topic.posts.order(:created_at).first
  end

  it "decrements cached forum posts_count" do
    expect { @first_post.destroy }.to change { forum.reload.posts_count }.by(-1)
  end

  it "decrements cached site posts_count" do
    expect { @first_post.destroy }.to change { site.reload.posts_count }.by(-1)
  end

  it "decrements cached user posts_count" do
    expect { @first_post.destroy }.to change { user.reload.posts_count }.by(-1)
  end

  it "fixes last_user_id" do
    @first_post.destroy
    expect(topic.reload.last_user).to eq(user)
  end

  it "fixes last_updated_at" do
    @first_post.destroy
    expect(topic.reload.last_updated_at).to eq(@second_post.created_at)
  end

  it "fixes last_post" do
    expect(topic.recent_post).to eq(@second_post)
    @second_post.destroy
    expect(topic.reload.recent_post).to eq(@first_post)
  end
end

RSpec.describe Post, "being deleted as sole post in topic" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }

  it "clears topic" do
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")
    post = topic.posts.first
    post.destroy
    expect { topic.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end
end

RSpec.describe Post, "#editable_by?" do
  let(:user) { instance_double(User, id: 1) }
  let(:forum) { instance_double(Forum) }
  let(:post) { Post.new }

  it "restricts user for other post" do
    allow(user).to receive(:moderator_of?).and_return(false)
    expect(post).not_to be_editable_by(user)
  end

  it "allows user who owns the post" do
    post.user_id = user.id
    allow(user).to receive(:moderator_of?).and_return(false)
    expect(post).to be_editable_by(user)
  end

  it "allows moderator" do
    allow(post).to receive(:forum).and_return(forum)
    allow(user).to receive(:moderator_of?).with(forum).and_return(true)
    expect(post).to be_editable_by(user)
  end

  it "restricts moderator for other forum" do
    allow(post).to receive(:forum).and_return(forum)
    allow(user).to receive(:moderator_of?).with(forum).and_return(false)
    expect(post).not_to be_editable_by(user)
  end
end
