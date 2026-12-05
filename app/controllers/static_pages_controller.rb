class StaticPagesController < ApplicationController
  def top
    filters = params.permit(:q, :category, :difficulty)
    @query = filters[:q].to_s.strip.first(100)
    @category = filters[:category].to_s
    @difficulty = filters[:difficulty].to_s
    @categories = Exercise.distinct.order(:category).pluck(:category).flat_map { |name| name.split("・") }.uniq
    results = Exercise.order(:id)
    if @query.present?
      pattern = "%#{Exercise.sanitize_sql_like(@query)}%"
      results = results.where("name ILIKE :query OR (guide -> 0 ->> 1) ILIKE :query", query: pattern)
    end
    results = results.where("? = ANY(string_to_array(category, '・'))", @category) if @category.present?
    results = results.where(difficulty: @difficulty) if @difficulty.present?
    @exercises = results.to_a
    @saved_exercises = current_user ? current_user.bookmarks.includes(:exercise).order(created_at: :desc, id: :desc).to_a : []
    @saved_ids = @saved_exercises.map(&:exercise_id).to_set
  end
end
