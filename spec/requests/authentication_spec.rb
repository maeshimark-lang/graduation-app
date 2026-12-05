require "rails_helper"

RSpec.describe "Authentication", type: :request do
  let(:user) { create(:user) }
  let(:exercise) do
    Exercise.create!(slug: "spec-auth-exercise", name: "認証検証用種目", category: "脚", guide: [ [ "効く部位", [ "大臀筋" ] ] ])
  end

  it "authenticates with valid credentials and ends the session on logout" do
    post login_path, params: { email: user.email.upcase, password: user.password }
    expect(response).to redirect_to(root_path(anchor: "saved"))
    follow_redirect!
    expect(Nokogiri::HTML(response.body).at_css("#saved-count").text).to eq("保存件数：0件")

    delete logout_path
    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response.body).to include("保存済み種目を確認するにはログインしてください")
    expect { post exercise_bookmark_path(exercise) }.not_to change(Bookmark, :count)
    expect(response).to redirect_to(login_path)
  end

  it "does not authenticate with the wrong password or missing credentials" do
    post login_path, params: { email: user.email, password: "wrong-password" }
    expect(response).to have_http_status(422)
    expect(response.body).to include("メールアドレスまたはパスワードが正しくありません")
    post login_path, params: { email: user.email }
    expect(response).to have_http_status(422)
    get root_path
    expect(response.body).to include("保存済み種目を確認するにはログインしてください")
  end

  it "requires login for bookmark writes and allows a guest to log out safely" do
    path = exercise_bookmark_path(exercise)
    user.bookmarks.create!(exercise: exercise)
    expect { post path }.not_to change(Bookmark, :count)
    expect(response).to redirect_to(login_path)
    expect { delete path }.not_to change(Bookmark, :count)
    expect(response).to redirect_to(login_path)
    delete logout_path
    expect(response).to redirect_to(root_path)
  end
end
