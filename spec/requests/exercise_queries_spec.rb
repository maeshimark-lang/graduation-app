require "rails_helper"

RSpec.describe "Exercise catalog queries", type: :request do
  let!(:chest) { create_exercise("spec-push-up", "検証用プッシュアップ", "胸", "大胸筋（検証用）") }
  let!(:legs) { create_exercise("spec-lunge", "検証用ランジ", "脚", "大腿四頭筋") }
  let!(:back) { create_exercise("spec-superman", "検証用スーパーマン", "背中", "脊柱起立筋") }

  def create_exercise(slug, name, category, muscle)
    Exercise.create!(slug: slug, name: name, category: category, difficulty: "初級", guide: [ [ "効く部位", [ muscle ] ] ])
  end

  def document
    Nokogiri::HTML(response.body)
  end

  it "renders the public catalog and combined search without Bullet warnings" do
    expect(Bullet.enable?).to be(true)
    get root_path
    expect(response).to have_http_status(:ok)
    expect(document.css("#dictionary li h3").map { |node| node.text.strip }).to include(chest.name, legs.name, back.name)

    get root_path, params: { q: "大胸筋（検証用）", category: "胸", difficulty: "初級" }
    expect(response).to have_http_status(:ok)
    expect(document.at_css("#results-count").text).to eq("検索結果：1件")
    expect(document.at_css("#dictionary li h3").text.strip).to eq(chest.name)
  end

  it "loads saved exercises in a single additional query" do
    user = create(:user)
    [ chest, legs, back ].each { |exercise| user.bookmarks.create!(exercise: exercise) }
    post login_path, params: { email: user.email, password: user.password }
    expect(response).to redirect_to(root_path(anchor: "saved"))

    exercise_queries = []
    subscriber = lambda do |*args|
      sql = args.last[:sql]
      exercise_queries << sql if sql.match?(/\ASELECT\b.*\bFROM "exercises"/i)
    end
    ActiveSupport::Notifications.subscribed(subscriber, "sql.active_record") { get root_path }

    expect(response).to have_http_status(:ok)
    expect(document.css("#saved li a").map(&:text)).to contain_exactly(chest.name, legs.name, back.name)
    expect(exercise_queries.size).to eq(4) # 部位候補・検索候補・種目一覧・保存済み種目の先読み
  end
end
