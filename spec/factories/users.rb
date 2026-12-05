FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "factory-user-#{n}@example.com" }
    password { "factory-test-password" }
    password_confirmation { password }
  end
end
