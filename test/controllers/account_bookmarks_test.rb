require "test_helper"

class AccountBookmarksTest < ActionDispatch::IntegrationTest
  test "bookmarks require login, persist across sessions and isolate accounts" do
    password = "test-password-123"
    exercise = Exercise.create!(slug: "test-bookmark-plank", name: "プランク", category: "体幹", guide: [ [ "効く部位", [ "腹直筋" ] ] ])
    path = exercise_bookmark_path(exercise)
    get root_path
    assert_select "a[href='#{login_path}']", text: "ログインして保存"
    assert_no_difference "Bookmark.count" do
      post path
      assert_redirected_to login_path
      delete path
      assert_redirected_to login_path
    end

    post signup_path, params: { user: { email: "first@example.com", password: password, password_confirmation: password } }
    assert_redirected_to root_path(anchor: "dictionary")
    assert_difference "Bookmark.count", 1 do
      post path
      post path
    end
    get root_path
    assert_select "#saved-count", text: "保存件数：1件"
    assert_select "#saved li a", text: exercise.name
    delete logout_path

    other = open_session
    other.post signup_path, params: { user: { email: "second@example.com", password: password, password_confirmation: password } }
    other.get root_path
    other.assert_select "#saved-count", text: "保存件数：0件"
    assert_no_difference "Bookmark.count" do
      other.delete path
    end

    new_device = open_session
    new_device.post login_path, params: { email: "first@example.com", password: password }
    new_device.assert_redirected_to root_path(anchor: "saved")
    new_device.get root_path
    new_device.assert_select "#saved li a", text: exercise.name
    assert_difference "Bookmark.count", -1 do
      new_device.delete path
    end
    new_device.get root_path
    new_device.assert_select "#saved-count", text: "保存件数：0件"
  end
end
