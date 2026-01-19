module Tweets
  class TweetsController < ApplicationController
    before_action :set_parent_tweet

    def create
      @tweet = current_user.tweets.build(tweet_params)
      @tweet.parent_id = @parent_tweet.id

      respond_to do |format|
        if @tweet.save
          format.turbo_stream { redirect_to tweet_path(@tweet), status: :see_other }
          format.html { redirect_to tweet_path(@tweet) }
        else
          format.html { redirect_to tweet_path(@parent_tweet), alert: @tweet.errors.full_messages.first }
        end
      end
    end

    private

    def set_parent_tweet
      @parent_tweet = Tweet.find(params[:tweet_id])
    end

    def tweet_params
      params.require(:tweet).permit(:body, :image)
    end
  end
end
