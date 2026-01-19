class UsersController < ApplicationController
  before_action :set_user

  def show
    @tweets = @user.tweets.with_includes.order(created_at: :desc)
  end

  def follow
    current_user.follow(@user)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("follow_button_#{@user.id}", partial: "users/follow_button", locals: { user: @user }) }
      format.html { redirect_to user_path(@user.username) }
    end
  end

  def unfollow
    current_user.unfollow(@user)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("follow_button_#{@user.id}", partial: "users/follow_button", locals: { user: @user }) }
      format.html { redirect_to user_path(@user.username) }
    end
  end

  private

  def set_user
    @user = User.find_by!(username: params[:username])
  end
end
