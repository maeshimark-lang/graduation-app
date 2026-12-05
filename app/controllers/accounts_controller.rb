class AccountsController < ApplicationController
  rate_limit to: 5, within: 3.minutes, only: :create

  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: [ :email, :password, :password_confirmation ]))
    if @user.save
      sign_in(@user)
      redirect_to root_path(anchor: "dictionary"), status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @user.errors.add(:email, "は既に登録されています")
    render :new, status: :unprocessable_entity
  end
end
