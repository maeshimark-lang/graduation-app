class SavedExercise < ApplicationRecord
  belongs_to :exercise
  validates :owner_digest, presence: true
end
