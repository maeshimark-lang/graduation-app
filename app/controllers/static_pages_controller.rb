class StaticPagesController < ApplicationController
  include BookmarkOwner

  def top
    response.headers["Cache-Control"] = "private, no-store"
    @exercises = Exercise.order(:id)
    @saved_exercises = browser_bookmarks.includes(:exercise).order(created_at: :desc, id: :desc).to_a
    @saved_ids = @saved_exercises.map(&:exercise_id).to_set
  end
end
