require "test_helper"

class SavedExercisesControllerTest < ActionDispatch::IntegrationTest
  test "bookmarks persist after reload, are unique, and are isolated by browser" do
    exercise = Exercise.create!(slug: "test-squat", name: "スクワット", category: "脚", guide: [ [ "効く部位", [ "大腿四頭筋" ] ] ])
    path = exercise_saved_exercise_path(exercise)
    get root_path
    assert_select "#dictionary summary", text: exercise.name

    assert_difference "SavedExercise.count", 1 do
      post path
      post path
    end
    assert_redirected_to root_path(anchor: "saved")
    2.times do
      get root_path
      assert_select "#saved li a", text: exercise.name
    end

    other_browser = open_session
    other_browser.get root_path
    other_browser.assert_select "#saved li", count: 0
    assert_no_difference "SavedExercise.count" do
      other_browser.delete path
    end
    assert_difference "SavedExercise.count", -1 do
      delete path
    end
    get root_path
    assert_select "#saved li", count: 0
  end
end
