class Tweet < ApplicationRecord
  belongs_to :user
  belongs_to :retweet_of, class_name: "Tweet", optional: true
  belongs_to :parent, class_name: "Tweet", optional: true
  has_many :retweets, class_name: "Tweet", foreign_key: "retweet_of_id", dependent: :destroy
  has_many :replies, class_name: "Tweet", foreign_key: "parent_id", dependent: :destroy
  has_many :likes, as: :likeable, dependent: :destroy
  has_one_attached :image, dependent: :destroy

  after_commit :process_image_variants, on: [:create, :update], if: -> { image.attached? }

  validates :body, presence: true, length: { maximum: 280 }, unless: -> { retweet? || image.attached? }
  validate :image_size_and_type
  validate :body_or_image_present

  IMAGE_MAX_SIZE = 5.megabytes
  IMAGE_CONTENT_TYPES = %w[image/jpeg image/jpg image/png image/webp].freeze

  scope :with_includes, -> { includes(:user, retweet_of: :user, parent: :user) }
  scope :top_level, -> { where(parent_id: nil, retweet_of_id: nil) }

  def retweet?
    retweet_of_id.present?
  end

  def reply?
    parent_id.present?
  end

  def original_tweet
    retweet_of || self
  end

  def retweeted_by?(user)
    retweets.exists?(user: user)
  end

  def likes_count
    likes.count
  end

  def replies_count
    replies.count
  end

  def retweets_count
    retweets.count
  end

  private

  def image_size_and_type
    return unless image.attached?

    unless image.byte_size <= IMAGE_MAX_SIZE
      errors.add(:image, "must be less than #{IMAGE_MAX_SIZE / 1.megabyte}MB")
    end

    unless IMAGE_CONTENT_TYPES.include?(image.content_type)
      errors.add(:image, "must be a JPEG, PNG, or WebP image")
    end
  end

  def body_or_image_present
    return if retweet?
    return if body.present? || image.attached?

    errors.add(:base, "must have either text or an image")
  end

  def process_image_variants
    return unless image.attached? && image.variable?

    ProcessTweetImageVariantsJob.perform_later(id)

    begin
      image.variant(
        resize_to_limit: [600, 600],
        saver: { quality: 85, strip: true }
      ).processed
    rescue => e
      Rails.logger.error "Failed to process 600px tweet image variant for tweet #{id}: #{e.message}"
    end
  end
end
