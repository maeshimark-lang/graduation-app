class ExercisesController < ApplicationController
  def show
    @exercise = Exercise.find(params[:id])
    @saved = current_user&.bookmarks&.exists?(exercise: @exercise)
  end
end
