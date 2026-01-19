class MigrateCommentsToTweets < ActiveRecord::Migration[8.0]
  def up
    return unless table_exists?(:comments)
    
    count = connection.select_value("SELECT COUNT(*) FROM comments") rescue 0
    return if count.zero?
    
    connection.execute("PRAGMA foreign_keys = OFF")
    
    execute <<-SQL
      INSERT INTO tweets (id, body, user_id, parent_id, created_at, updated_at)
      SELECT id + 1000000, body, user_id, 
             CASE WHEN parent_id IS NOT NULL THEN parent_id + 1000000 ELSE NULL END,
             created_at, updated_at
      FROM comments
      ORDER BY parent_id NULLS FIRST, id
    SQL
    
    execute <<-SQL
      UPDATE likes
      SET likeable_type = 'Tweet', likeable_id = likeable_id + 1000000
      WHERE likeable_type = 'Comment'
    SQL
    
    connection.execute("PRAGMA foreign_keys = ON")
  end

  def down
    execute("DELETE FROM tweets WHERE id > 1000000")
    execute("DELETE FROM likes WHERE likeable_type = 'Tweet' AND likeable_id > 1000000")
  end
end
