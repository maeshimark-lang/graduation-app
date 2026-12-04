class SavedExercisesController < ApplicationController
  include BookmarkOwner

  def create
    exercise = Exercise.find(params[:exercise_id])
    browser_bookmarks.create_or_find_by!(exercise: exercise)
    redirect_to root_path(anchor: "saved"), status: :see_other, notice: "種目を保存しました。"
  end

  def destroy
    browser_bookmarks.where(exercise_id: params[:exercise_id]).delete_all
    redirect_to root_path(anchor: "saved"), status: :see_other, notice: "種目の保存を解除しました。"
  end
end
