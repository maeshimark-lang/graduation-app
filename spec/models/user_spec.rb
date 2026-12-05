require "rails_helper"

RSpec.describe User, type: :model do
  it "builds and persists a valid user" do
    expect(build(:user)).to be_valid
    expect(create(:user)).to be_persisted
  end

  {
    email: [ "", "invalid-email", "#{'a' * 244}@example.com" ],
    password: [ nil, "too-short", "a" * 73 ],
    password_confirmation: [ nil, "different-password" ]
  }.each do |attribute, invalid_values|
    invalid_values.each_with_index do |value, index|
      it "rejects invalid #{attribute} (case #{index + 1})" do
        user = build(:user)
        user.public_send("#{attribute}=", value)
        expect(user).not_to be_valid
        expect(user.errors[attribute]).not_to be_empty
      end
    end
  end

  it "rejects duplicate emails even with case and surrounding whitespace differences" do
    existing = create(:user)
    duplicate = build(:user, email: " #{existing.email.upcase} ")
    expect(duplicate).not_to be_valid
    expect(duplicate.errors.of_kind?(:email, :taken)).to be(true)
  end
end
