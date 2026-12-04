class Exercise < ApplicationRecord
  has_many :saved_exercises, dependent: :destroy
  validates :slug, :name, :category, :guide, presence: true
end
