require 'open-uri'

def attach_image_from_url(record, attachment_name, url, filename, content_type = 'image/jpeg')
  begin
    downloaded_image = URI.open(url, read_timeout: 10)
    record.send(attachment_name).attach(
      io: downloaded_image,
      filename: filename,
      content_type: content_type
    )
  rescue => e
    puts "Warning: Failed to attach image from #{url}: #{e.message}"
  end
end

puts "Creating users..."

alice = User.create!(
  username: "alice",
  email: "alice@example.com",
  password: "password123",
  display_name: "Alice",
  bio: "hot take factory 🏭 | opinions are free | she/her"
)

bob = User.create!(
  username: "bob",
  email: "bob@example.com",
  password: "password123",
  display_name: "Bob",
  bio: "chronically online | professional overthinker | he/him"
)

charlie = User.create!(
  username: "charlie",
  email: "charlie@example.com",
  password: "password123",
  display_name: "Charlie",
  bio: "ratio enthusiast | main character energy | they/them"
)

puts "Attaching avatars..."
attach_image_from_url(alice, :avatar, "https://picsum.photos/400/400", "alice_avatar.jpg")
attach_image_from_url(bob, :avatar, "https://picsum.photos/400/400", "bob_avatar.jpg")

puts "Creating follows..."
alice.follow(bob)
alice.follow(charlie)
bob.follow(alice)
charlie.follow(alice)
charlie.follow(bob)

puts "Creating standalone tweets..."
tweet1 = alice.tweets.create!(body: "unpopular opinion: pineapple belongs on pizza and if you disagree you're wrong")
tweet2 = bob.tweets.create!(body: "me: *opens twitter*\n\nalso me: why am I like this")
tweet3 = charlie.tweets.create!(body: "wake up babe new ratio just dropped")
tweet4 = alice.tweets.create!(body: "coding at 3am hits different. the bugs become features and the features become bugs")
tweet5 = bob.tweets.create!(body: "if you don't reply to this tweet in 0.5 seconds you have to admit that JavaScript is actually fine")
tweet6 = charlie.tweets.create!(body: "the way people use 'literally' figuratively is literally driving me insane")
tweet7 = alice.tweets.create!(body: "Rails > everything else. fight me.")
tweet8 = bob.tweets.create!(body: "just built something cool, check it out")
tweet9 = charlie.tweets.build(body: nil)
attach_image_from_url(tweet9, :image, "https://picsum.photos/800/600", "tweet9_image.jpg")
tweet9.save!
tweet10 = alice.tweets.create!(body: "this is fine 🔥")

puts "Attaching images to tweets..."
attach_image_from_url(tweet2, :image, "https://picsum.photos/800/600", "tweet2_image.jpg")
attach_image_from_url(tweet4, :image, "https://picsum.photos/800/600", "tweet4_image.jpg")
attach_image_from_url(tweet8, :image, "https://picsum.photos/800/600", "tweet8_image.jpg")
attach_image_from_url(tweet10, :image, "https://picsum.photos/800/600", "tweet10_image.jpg")

puts "Creating reply threads..."
reply1 = bob.tweets.create!(body: "this is the worst take I've ever seen and I've seen a lot", parent_id: tweet1.id)
reply2 = charlie.tweets.create!(body: "based", parent_id: tweet1.id)
reply3 = alice.tweets.create!(body: "stay mad", parent_id: reply1.id)
reply4 = bob.tweets.create!(body: "I will die on this hill", parent_id: reply3.id)
reply5 = charlie.tweets.create!(body: "same energy", parent_id: tweet2.id)
reply6 = alice.tweets.create!(body: "real", parent_id: tweet3.id)
reply7 = bob.tweets.create!(body: "you're not wrong", parent_id: tweet4.id)
reply8 = charlie.tweets.create!(body: "this but unironically", parent_id: tweet5.id)
reply9 = alice.tweets.build(body: nil, parent_id: tweet8.id)
attach_image_from_url(reply9, :image, "https://picsum.photos/600/400", "reply9_image.jpg")
reply9.save!

puts "Attaching images to replies..."
attach_image_from_url(reply5, :image, "https://picsum.photos/600/400", "reply5_image.jpg")

puts "Creating retweets..."
bob.tweets.create!(retweet_of: tweet1)
charlie.tweets.create!(retweet_of: tweet4)
alice.tweets.create!(retweet_of: tweet3)
bob.tweets.create!(retweet_of: tweet6)

puts "Creating likes..."
Like.create!(user: bob, likeable: tweet1)
Like.create!(user: charlie, likeable: tweet1)
Like.create!(user: alice, likeable: tweet2)
Like.create!(user: charlie, likeable: tweet2)
Like.create!(user: alice, likeable: tweet3)
Like.create!(user: bob, likeable: tweet3)
Like.create!(user: bob, likeable: tweet4)
Like.create!(user: charlie, likeable: tweet4)
Like.create!(user: alice, likeable: tweet5)
Like.create!(user: charlie, likeable: tweet5)
Like.create!(user: bob, likeable: tweet6)
Like.create!(user: alice, likeable: tweet6)
Like.create!(user: bob, likeable: tweet7)
Like.create!(user: charlie, likeable: tweet7)
Like.create!(user: alice, likeable: reply1)
Like.create!(user: charlie, likeable: reply1)
Like.create!(user: bob, likeable: reply2)
Like.create!(user: alice, likeable: reply3)
Like.create!(user: bob, likeable: reply4)
Like.create!(user: charlie, likeable: reply5)
Like.create!(user: alice, likeable: reply6)
Like.create!(user: bob, likeable: reply7)
Like.create!(user: bob, likeable: tweet8)
Like.create!(user: charlie, likeable: tweet8)
Like.create!(user: alice, likeable: tweet9)
Like.create!(user: bob, likeable: tweet9)
Like.create!(user: charlie, likeable: tweet10)
Like.create!(user: bob, likeable: reply9)

standalone_count = Tweet.where(parent_id: nil, retweet_of_id: nil).count
replies_count = Tweet.where.not(parent_id: nil).count
retweets_count = Tweet.where.not(retweet_of_id: nil).count

puts "Seeding complete! Created #{User.count} users, #{standalone_count} standalone tweets, #{replies_count} replies, #{retweets_count} retweets, #{Like.count} likes, and #{Follow.count} follows."
puts ""
puts "You can log in with:"
puts "  Email: alice@example.com"
puts "  Password: password123"
