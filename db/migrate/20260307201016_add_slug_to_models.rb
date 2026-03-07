class AddSlugToModels < ActiveRecord::Migration[8.0]
  def change
    add_column :forums, :slug, :string
    add_index :forums, :slug, unique: true

    add_column :topics, :slug, :string
    add_index :topics, [:forum_id, :slug], unique: true

    add_column :users, :slug, :string
    add_index :users, [:site_id, :slug], unique: true
  end
end
