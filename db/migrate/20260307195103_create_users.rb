class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :login
      t.string :email
      t.string :password_digest
      t.string :remember_token
      t.datetime :remember_token_expires_at
      t.string :activation_code, limit: 40
      t.datetime :activated_at
      t.string :state, default: "passive"
      t.datetime :deleted_at
      t.boolean :admin, default: false
      t.integer :site_id
      t.datetime :last_login_at
      t.text :bio_html
      t.datetime :last_seen_at
      t.string :website
      t.integer :posts_count, default: 0
      t.string :bio
      t.string :display_name
      t.string :permalink

      t.timestamps
    end

    add_index :users, :last_seen_at
    add_index :users, [:site_id, :permalink], name: "index_site_users_on_permalink"
    add_index :users, [:site_id, :posts_count], name: "index_site_users_on_posts_count"
  end
end
