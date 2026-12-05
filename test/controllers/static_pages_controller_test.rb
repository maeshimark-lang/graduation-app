require "test_helper"

class StaticPagesControllerTest < ActionDispatch::IntegrationTest
  test "top page renders the Japanese introduction" do
    get root_url
    assert_response :success
    assert_select "html[lang=ja]"
    assert_select "h1", text: /鍛えるを、/
    assert_select "section#about h2", text: "トレ辞書とは"
    assert_select "a[href='#about']", text: "トレ辞書とは"
  end

  test "hero photo and navigation targets render" do
    get root_url
    assert_response :success
    assert_select "img[src='/images/training-hero.jpg'][fetchpriority='high']"
    %w[dictionary about saved].each do |target|
      assert_select "nav a[href='##{target}'] svg"
      assert_select "section##{target}"
    end
    assert_select "section#saved", text: /保存済み種目を確認するにはログイン/
  end

  test "health endpoint responds successfully" do
    get rails_health_check_url
    assert_response :success
  end
end
