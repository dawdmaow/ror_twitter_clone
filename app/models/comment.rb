class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :tweet
  belongs_to :parent, class_name: "Comment", optional: true
  has_many :replies, class_name: "Comment", foreign_key: "parent_id", dependent: :destroy
  has_many :likes, as: :likeable, dependent: :destroy

  validates :body, presence: true, length: { maximum: 280 }

  scope :root_comments, -> { where(parent_id: nil) }

  def likes_count
    likes.count
  end

  def replies_count
    replies.count
  end
end
