require "rails_helper"

RSpec.describe "Public experience", type: :request do
  it "publishes static social metadata and accessible search controls" do
    Exercise.create!(slug: "public-experience", name: "公開画面検証", category: "胸", difficulty: "初級", guide: [ [ "効く部位", [ "大胸筋" ] ] ])

    get root_path

    expect(response).to have_http_status(:ok)
    page = Nokogiri::HTML(response.body)
    expect(page.at_css('meta[property="og:title"]')["content"]).to eq("トレ辞書 | 鍛えるを、理解する。")
    expect(page.at_css('meta[property="og:image"]')["content"]).to end_with("/images/training-hero.jpg")
    expect(page.at_css('meta[name="twitter:card"]')["content"]).to eq("summary_large_image")
    expect(page.at_css('input[name="q"][role="combobox"]')["aria-controls"]).to eq("exercise-suggestions")
    expect(page.at_css('ul#exercise-suggestions[role="listbox"]')).to be_present
    expect(page.css("#how-to-use li").size).to eq(3)
    expect(page.at_css('form input[type="submit"][data-loading-target="button"]')["data-loading-target"]).to eq("button")
  end

  it "keeps the terms and privacy policy public" do
    get terms_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("利用規約")

    get privacy_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("プライバシーポリシー")
    expect(response.body).to include("ログイン状態を維持するためCookieを使用します")
  end
end
