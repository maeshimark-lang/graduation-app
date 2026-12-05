# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

sections = { "muscles" => "効く部位", "steps" => "正しい動作", "mechanics" => "運動学のポイント", "benefits" => "期待できる効果" }
Exercise.transaction do
  YAML.safe_load_file(Rails.root.join("db/data/exercises.yml")).each do |entry|
    exercise = Exercise.find_or_initialize_by(slug: entry.fetch("slug"))
    guide = sections.map { |key, title| [ title, entry.fetch(key) ] }
    exercise.update!(name: entry.fetch("name"), category: entry.fetch("category"), difficulty: entry.fetch("difficulty"), guide: guide)
  end
end
