class CreateTweets < ActiveRecord::Migration[8.0]
  def change
    create_table :tweets do |t|
      t.text :body
      t.references :user, null: false, foreign_key: true
      t.integer :retweet_of_id

      t.timestamps
    end
    add_index :tweets, :retweet_of_id
  end
end
