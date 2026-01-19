class AddParentIdToTweets < ActiveRecord::Migration[8.0]
  def change
    add_column :tweets, :parent_id, :integer, null: true
    add_index :tweets, :parent_id
    add_foreign_key :tweets, :tweets, column: :parent_id
  end
end
