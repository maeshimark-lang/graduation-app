require "test_helper"

class ExerciseCatalogTest < ActionDispatch::IntegrationTest
  test "public search combines muscle, body part and difficulty with accurate counts" do
    squat = Exercise.create!(slug: "squat", name: "検証用スクワット", category: "脚", difficulty: "中級", guide: [ [ "効く部位", [ "大臀筋（検証用）" ] ] ])
    Exercise.create!(slug: "bridge", name: "ブリッジ", category: "脚", difficulty: "初級", guide: [ [ "効く部位", [ "大臀筋（検証用）" ] ] ])
    Exercise.create!(slug: "test-catalog-deadlift", name: "デッドリフト", category: "背中・脚", difficulty: "中級", guide: [ [ "効く部位", [ "広背筋" ] ] ])
    get root_path, params: { q: "大臀筋（検証用）", category: "脚", difficulty: "中級" }
    assert_response :success
    assert_select "#results-count", text: "検索結果：1件"
    assert_select "#dictionary li", count: 1
    assert_select "#dictionary a[href='#{exercise_path(squat)}']", text: squat.name
    get exercise_path(squat)
    assert_select "h1", text: squat.name
    get root_path, params: { q: "検証用スクワット" }
    assert_select "#results-count", text: "検索結果：1件"
    get root_path, params: { q: "%" }
    assert_select "#results-count", text: "検索結果：0件"
    assert_select "#dictionary p", text: /条件に一致する種目がありません/
    get root_path
    assert_select "#results-count", text: "検索結果：#{Exercise.count}件"
  end
end
