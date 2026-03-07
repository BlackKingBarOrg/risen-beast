class CreateForums < ActiveRecord::Migration[8.0]
  def change
    create_table :forums do |t|
      t.integer :site_id
      t.string :name
      t.string :description
      t.integer :topics_count, default: 0
      t.integer :posts_count, default: 0
      t.integer :position, default: 0
      t.text :description_html
      t.string :state, default: "public"
      t.string :permalink

      t.timestamps
    end

    add_index :forums, [:position, :site_id]
    add_index :forums, [:site_id, :permalink]
  end
end
