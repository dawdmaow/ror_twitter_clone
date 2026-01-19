module Tweets
  class RetweetsController < ApplicationController
    before_action :set_tweet

    def create
      @retweet = current_user.tweets.build(retweet_of: @tweet)
      @retweet.save
      @tweet.reload

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("retweet_#{@tweet.id}", partial: "tweets/retweet_button", locals: { tweet: @tweet }) }
        format.html { redirect_back fallback_location: root_path }
      end
    end

    def destroy
      @retweet = current_user.tweets.find_by(retweet_of: @tweet)
      @retweet&.destroy
      @tweet.reload

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("retweet_#{@tweet.id}", partial: "tweets/retweet_button", locals: { tweet: @tweet }) }
        format.html { redirect_back fallback_location: root_path }
      end
    end

    private

    def set_tweet
      @tweet = Tweet.find(params[:tweet_id])
    end
  end
end
