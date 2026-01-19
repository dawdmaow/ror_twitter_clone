class TweetsController < ApplicationController
  before_action :set_tweet, only: [ :show, :destroy ]

  def index
    following_ids = current_user.following.pluck(:id)
    @tweets = Tweet.where(user_id: [ current_user.id ] + following_ids)
                   .where(parent_id: nil, retweet_of_id: nil)
                   .with_includes
                   .order(created_at: :desc)
    @tweet = Tweet.new
  end

  def show
    @replies = @tweet.replies.includes(:user, :likes, :replies, :parent).order(created_at: :asc)
    @reply = Tweet.new
  end

  def create
    @tweet = current_user.tweets.build(tweet_params)

    respond_to do |format|
      if @tweet.save
        format.turbo_stream { redirect_to tweet_path(@tweet), status: :see_other }
        format.html { redirect_to tweet_path(@tweet) }
      else
        format.html { redirect_to root_path, alert: @tweet.errors.full_messages.first }
      end
    end
  end

  def destroy
    if @tweet.user == current_user
      @tweet.destroy
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @tweet.parent_id.present? ? tweet_path(@tweet.parent_id) : root_path, notice: "Tweet deleted" }
      end
    else
      redirect_to root_path, alert: "You can only delete your own tweets"
    end
  end

  private

  def set_tweet
    @tweet = Tweet.includes(:parent, parent: :user).find(params[:id])
  end

  def tweet_params
    params.require(:tweet).permit(:body, :parent_id, :image)
  end
end
