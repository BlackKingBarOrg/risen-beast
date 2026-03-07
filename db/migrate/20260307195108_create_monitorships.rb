class CreateMonitorships < ActiveRecord::Migration[8.0]
  def change
    create_table :monitorships do |t|
      t.integer :user_id
      t.integer :topic_id
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
