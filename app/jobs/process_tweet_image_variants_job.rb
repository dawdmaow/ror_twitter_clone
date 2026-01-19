class ProcessTweetImageVariantsJob < ApplicationJob
  queue_as :default

  def perform(tweet_id)
    tweet = Tweet.find_by(id: tweet_id)
    return unless tweet&.image&.attached? && tweet.image.variable?

    [600, 1200].each do |size|
      tweet.image.variant(
        resize_to_limit: [size, size],
        saver: { quality: 85, strip: true }
      ).processed
    rescue => e
      Rails.logger.error "Failed to process #{size}px tweet image variant for tweet #{tweet_id}: #{e.message}"
    end
  end
end
