class User < ApplicationRecord
  has_secure_password
  has_many :bookmarks, dependent: :destroy
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true, uniqueness: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password_confirmation, presence: true, on: :create
  validates :password, length: { minimum: 12 }, if: -> { password.present? }
end
