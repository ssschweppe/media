require "test_helper"

class PasswordDemoTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  test "демо не отправляет письма и не меняет пароль" do
    user = User.create!(email: "demo@sample.test", nickname: "Демо", password: SecureRandom.hex(12))
    get new_user_session_path
    assert_select "a[href=?]", password_demo_path, "Забыли пароль?"
    assert_no_emails do
      assert_no_changes -> { user.reload.encrypted_password } do
        get password_demo_path
        assert_response :success
        assert_select ".auth-panel input[type=email][required]:not([name])"
        get password_demo_path(step: "confirmation")
        assert_response :success
        assert_select "h1", "Проверьте почту"
        assert_select ".auth-stage a[href=?]", new_user_session_path
      end
    end
  end
end
