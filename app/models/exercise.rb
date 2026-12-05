class Exercise < ApplicationRecord
  has_many :saved_exercises, dependent: :destroy
  has_many :bookmarks, dependent: :destroy
  DIFFICULTIES = %w[初級 中級].freeze
  validates :difficulty, inclusion: { in: DIFFICULTIES }
  validates :slug, :name, :category, :guide, presence: true
end
