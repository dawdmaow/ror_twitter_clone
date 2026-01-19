class CommentsController < ApplicationController
  before_action :set_tweet
  before_action :set_comment, only: [ :destroy ]

  def create
    @comment = @tweet.comments.build(comment_params)
    @comment.user = current_user

    respond_to do |format|
      if @comment.save
        @parent_comment = @comment.parent if @comment.parent_id.present?
        format.turbo_stream
        format.html { redirect_to tweet_path(@tweet) }
      else
        format.html { redirect_to tweet_path(@tweet), alert: @comment.errors.full_messages.first }
      end
    end
  end

  def destroy
    if @comment.user == current_user
      @comment.destroy
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to tweet_path(@tweet), notice: "Comment deleted" }
      end
    else
      redirect_to tweet_path(@tweet), alert: "You can only delete your own comments"
    end
  end

  private

  def set_tweet
    @tweet = Tweet.find(params[:tweet_id])
  end

  def set_comment
    @comment = @tweet.comments.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:body, :parent_id)
  end
end
