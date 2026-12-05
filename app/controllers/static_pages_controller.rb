class StaticPagesController < ApplicationController
  def top
    filters = params.permit(:q, :category, :difficulty)
    @catalog = ExerciseCatalog.new(query: filters[:q], category: filters[:category], difficulty: filters[:difficulty])
    @exercises = @catalog.results.to_a
    @saved_exercises = current_user ? current_user.bookmarks.for_display.to_a : []
    @saved_ids = @saved_exercises.map(&:exercise_id).to_set
  end
end
