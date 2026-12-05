class SessionsController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: :create

  def new
  end

  def create
    credentials = params.permit(:email, :password)
    if credentials[:email].present? && credentials[:password].present? && (user = User.authenticate_by(credentials))
      sign_in(user)
      redirect_to root_path(anchor: "saved"), status: :see_other, notice: "ログインしました。"
    else
      flash.now[:alert] = "メールアドレスまたはパスワードが正しくありません。"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, status: :see_other
  end
end
