class User < ApplicationRecord
  has_secure_password
  has_one_attached :avatar, dependent: :destroy

  after_commit :process_avatar_variants, on: [:create, :update], if: -> { avatar.attached? }

  validates :username, presence: true, uniqueness: { case_sensitive: false },
            length: { minimum: 3, maximum: 20 },
            format: { with: /\A[a-zA-Z0-9_]+\z/, message: "can only contain letters, numbers, and underscores" }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
  validates :display_name, presence: true, length: { maximum: 50 }
  validates :bio, length: { maximum: 160 }
  validate :avatar_size_and_type

  AVATAR_MAX_SIZE = 5.megabytes
  AVATAR_CONTENT_TYPES = %w[image/jpeg image/jpg image/png image/webp].freeze

  has_many :tweets, dependent: :destroy
  has_many :likes, dependent: :destroy

  has_many :active_follows, class_name: "Follow", foreign_key: "follower_id", dependent: :destroy
  has_many :passive_follows, class_name: "Follow", foreign_key: "followed_id", dependent: :destroy
  has_many :following, through: :active_follows, source: :followed
  has_many :followers, through: :passive_follows, source: :follower

  def follow(user)
    following << user unless self == user || following?(user)
  end

  def unfollow(user)
    following.delete(user)
  end

  def following?(user)
    following.include?(user)
  end

  def avatar_variant(size)
    return nil unless avatar.attached?
    return avatar unless avatar.variable?

    avatar.variant(
      resize_to_fill: [size, size],
      saver: { quality: 85, strip: true }
    )
  end

  def avatar_thumbnail
    avatar_variant(100)
  end

  def display_name_or_username
    display_name.presence || username
  end

  private

  def avatar_size_and_type
    return unless avatar.attached?

    unless avatar.byte_size <= AVATAR_MAX_SIZE
      errors.add(:avatar, "must be less than #{AVATAR_MAX_SIZE / 1.megabyte}MB")
    end

    unless AVATAR_CONTENT_TYPES.include?(avatar.content_type)
      errors.add(:avatar, "must be a JPEG, PNG, or WebP image")
    end
  end

  def process_avatar_variants
    return unless avatar.attached? && avatar.variable?

    ProcessAvatarVariantsJob.perform_later(id)
    
    begin
      avatar_variant(48).processed
    rescue => e
      Rails.logger.error "Failed to process 48px avatar variant for user #{id}: #{e.message}"
    end
  end
end
