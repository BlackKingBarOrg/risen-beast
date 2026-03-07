class CreateSites < ActiveRecord::Migration[8.0]
  def change
    create_table :sites do |t|
      t.string :name
      t.string :host
      t.integer :topics_count, default: 0
      t.integer :users_count, default: 0
      t.integer :posts_count, default: 0
      t.text :description
      t.text :tagline

      t.timestamps
    end
  end
end
