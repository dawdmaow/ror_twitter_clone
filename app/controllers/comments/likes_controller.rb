module Comments
  class LikesController < ApplicationController
    before_action :set_comment

    def create
      @like = @comment.likes.build(user: current_user)
      @like.save

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("like_comment_#{@comment.id}", partial: "comments/like_button", locals: { comment: @comment }) }
        format.html { redirect_back fallback_location: root_path }
      end
    end

    def destroy
      @like = @comment.likes.find_by(user: current_user)
      @like&.destroy

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("like_comment_#{@comment.id}", partial: "comments/like_button", locals: { comment: @comment }) }
        format.html { redirect_back fallback_location: root_path }
      end
    end

    private

    def set_comment
      @comment = Comment.find(params[:comment_id])
    end
  end
end
