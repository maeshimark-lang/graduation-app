class Bookmark < ApplicationRecord
  belongs_to :user
  belongs_to :exercise
  scope :for_display, -> { includes(:exercise).order(created_at: :desc, id: :desc) }
end
