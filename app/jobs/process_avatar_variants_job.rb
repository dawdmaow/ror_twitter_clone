class ProcessAvatarVariantsJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user&.avatar&.attached? && user.avatar.variable?

    [40, 48, 96, 128].each do |size|
      user.avatar_variant(size).processed
    rescue => e
      Rails.logger.error "Failed to process avatar variant #{size}px for user #{user_id}: #{e.message}"
    end
  end
end
