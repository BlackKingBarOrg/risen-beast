require 'rails_helper'

RSpec.shared_examples "topic creation via post" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:attributes) { { body: "booya", title: "foo" } }

  it "sets topic's last_updated_at" do
    topic = do_post!
    expect(topic).not_to be_new_record
    expect(topic.reload.last_updated_at).to eq(topic.posts.first.created_at)
  end

  it "sets topic's last_user_id" do
    topic = do_post!
    expect(topic).not_to be_new_record
    expect(topic.reload.last_user).to eq(topic.posts.first.user)
  end

  it "increments Topic.count" do
    expect { do_post! }.to change { Topic.count }.by(1)
  end

  it "increments Post.count" do
    expect { do_post! }.to change { Post.count }.by(1)
  end

  it "increments cached site topics_count" do
    expect { do_post! }.to change { site.reload.topics_count }.by(1)
  end

  it "increments cached forum topics_count" do
    expect { do_post! }.to change { forum.reload.topics_count }.by(1)
  end

  it "increments cached site posts_count" do
    expect { do_post! }.to change { site.reload.posts_count }.by(1)
  end

  it "increments cached forum posts_count" do
    expect { do_post! }.to change { forum.reload.posts_count }.by(1)
  end

  it "increments cached user posts_count" do
    expect { do_post! }.to change { user.reload.posts_count }.by(1)
  end
end

RSpec.describe User, "#post for users" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let!(:admin) { create(:user, site: site) } # first user becomes admin
  let(:user) { create(:user, site: site) }   # second user is regular
  let(:attributes) { { body: "booya", title: "foo" } }

  def do_post!
    user.post(forum, attributes)
  end

  include_examples "topic creation via post"

  it "ignores sticky bit" do
    attributes[:sticky] = 1
    topic = do_post!
    expect(topic).not_to be_sticky
  end

  it "ignores locked bit" do
    attributes[:locked] = true
    topic = do_post!
    expect(topic).not_to be_locked
  end
end

RSpec.describe User, "#post for moderators" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let(:attributes) { { body: "booya", title: "foo" } }

  before do
    allow(user).to receive(:moderator_of?).and_return(true)
  end

  def do_post!
    user.post(forum, attributes)
  end

  include_examples "topic creation via post"

  it "sets sticky bit" do
    attributes[:sticky] = 1
    topic = do_post!
    expect(topic).to be_sticky
  end

  it "sets locked bit" do
    attributes[:locked] = true
    topic = do_post!
    expect(topic).to be_locked
  end
end

RSpec.describe User, "#post for admins" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site, admin: true) }
  let(:attributes) { { body: "booya", title: "foo" } }

  def do_post!
    user.post(forum, attributes)
  end

  include_examples "topic creation via post"

  it "sets sticky bit" do
    attributes[:sticky] = 1
    topic = do_post!
    expect(topic).not_to be_new_record
    expect(topic).to be_sticky
  end

  it "sets locked bit" do
    attributes[:locked] = true
    topic = do_post!
    expect(topic).not_to be_new_record
    expect(topic).to be_locked
  end
end

RSpec.shared_examples "topic revision" do
  it "ignores sticky bit for regular users" do
    allow(user).to receive(:moderator_of?).and_return(false)
    user.revise(topic, sticky: 1)
    expect(topic).not_to be_sticky
  end

  it "ignores locked bit for regular users" do
    allow(user).to receive(:moderator_of?).and_return(false)
    user.revise(topic, locked: true)
    expect(topic).not_to be_locked
  end
end

RSpec.describe User, "#revise(topic) for users" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let!(:admin) { create(:user, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }

  it "ignores sticky bit" do
    user.revise(topic, sticky: 1)
    expect(topic).not_to be_sticky
  end

  it "ignores locked bit" do
    user.revise(topic, locked: true)
    expect(topic).not_to be_locked
  end
end

RSpec.describe User, "#revise(topic) for moderators" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }

  before do
    allow(user).to receive(:moderator_of?).and_return(true)
  end

  it "sets sticky bit" do
    user.revise(topic, sticky: 1)
    expect(topic).to be_sticky
  end

  it "sets locked bit" do
    user.revise(topic, locked: true)
    expect(topic).to be_locked
  end
end

RSpec.describe User, "#revise(topic) for admins" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site, admin: true) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }

  it "sets sticky bit" do
    user.revise(topic, sticky: 1)
    expect(topic).to be_sticky
  end

  it "sets locked bit" do
    user.revise(topic, locked: true)
    expect(topic).to be_locked
  end
end

RSpec.describe User, "#reply" do
  let(:site) { create(:site) }
  let(:forum) { create(:forum, site: site) }
  let(:user) { create(:user, site: site) }
  let!(:topic) { create(:topic, forum: forum, user: user, site: site) }

  it "doesn't post if topic is locked" do
    topic.update_column(:locked, true)
    post = user.reply(topic, "booya")
    expect(post).to be_new_record
  end

  it "sets topic's last_updated_at" do
    post = user.reply(topic, "duane, i think you might be color blind.")
    expect(topic.reload.last_updated_at).to eq(post.created_at)
  end

  it "sets topic's last_user_id" do
    Topic.update_all("last_user_id = 3")
    post = user.reply(topic, "duane, i think you might be color blind.")
    expect(topic.reload.last_user).to eq(post.user)
  end

  it "increments Post.count" do
    expect {
      user.reply(topic, "duane, i think you might be color blind.")
    }.to change { Post.count }.by(1)
  end

  it "increments cached topic posts_count" do
    expect {
      user.reply(topic, "duane, i think you might be color blind.")
    }.to change { topic.reload.posts_count }.by(1)
  end

  it "increments cached forum posts_count" do
    expect {
      user.reply(topic, "duane, i think you might be color blind.")
    }.to change { forum.reload.posts_count }.by(1)
  end

  it "increments cached site posts_count" do
    expect {
      user.reply(topic, "duane, i think you might be color blind.")
    }.to change { site.reload.posts_count }.by(1)
  end

  it "increments cached user posts_count" do
    expect {
      user.reply(topic, "duane, i think you might be color blind.")
    }.to change { user.reload.posts_count }.by(1)
  end
end
