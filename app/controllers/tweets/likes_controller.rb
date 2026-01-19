module Tweets
  class LikesController < ApplicationController
    before_action :set_tweet

    def create
      @like = @tweet.likes.build(user: current_user)
      @like.save
      @tweet.reload

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("like_tweet_#{@tweet.id}", partial: "tweets/like_button", locals: { tweet: @tweet }) }
        format.html { redirect_back fallback_location: root_path }
      end
    end

    def destroy
      @like = @tweet.likes.find_by(user: current_user)
      @like&.destroy
      @tweet.reload

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("like_tweet_#{@tweet.id}", partial: "tweets/like_button", locals: { tweet: @tweet }) }
        format.html { redirect_back fallback_location: root_path }
      end
    end

    private

    def set_tweet
      @tweet = Tweet.find(params[:tweet_id])
    end
  end
end
