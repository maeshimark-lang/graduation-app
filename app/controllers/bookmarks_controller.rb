class BookmarksController < ApplicationController
  before_action :require_login

  def create
    exercise = Exercise.find(params[:exercise_id])
    current_user.bookmarks.create_or_find_by!(exercise: exercise)
    redirect_to root_path(anchor: "saved"), status: :see_other, notice: "種目を保存しました。"
  end

  def destroy
    current_user.bookmarks.where(exercise_id: params[:exercise_id]).delete_all
    redirect_to root_path(anchor: "saved"), status: :see_other, notice: "保存を解除しました。"
  end
end
