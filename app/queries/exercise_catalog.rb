class ExerciseCatalog
  attr_reader :query, :category, :difficulty

  def initialize(query: nil, category: nil, difficulty: nil)
    @query = query.to_s.strip.first(100)
    @category = category.to_s
    @difficulty = difficulty.to_s
  end

  def categories
    Exercise.distinct.order(:category).pluck(:category).flat_map { |name| name.split("・") }.uniq
  end

  def suggestions
    Exercise.order(:name).pluck(:name)
  end

  def results
    exercises = Exercise.order(:id)
    if query.present?
      pattern = "%#{Exercise.sanitize_sql_like(query)}%"
      exercises = exercises.where("name ILIKE :query OR (guide -> 0 ->> 1) ILIKE :query", query: pattern)
    end
    exercises = exercises.where("? = ANY(string_to_array(category, '・'))", category) if category.present?
    exercises = exercises.where(difficulty: difficulty) if difficulty.present?
    exercises
  end
end
