require "test_helper"

class Auth::SessionsControllerRateLimitTest < ActionDispatch::IntegrationTest
  # The test environment has a null cache store, which counts nothing.
  setup do
    Auth::SessionsController.cache_store.stubs(:increment).returns(1, 2, 3, 4, 5, 6)
  end

  test "tells the user when there were too many attempts" do
    5.times { post session_path, params: { email_address: "ana@utfpr.edu.br", password: "wrong" } }
    assert_equal "E-mail e/ou senha incorretos!", flash[:alert]

    post session_path, params: { email_address: "ana@utfpr.edu.br", password: "wrong" }
    follow_redirect!

    assert_select "[data-ui--toast-message-type-value='warning']" \
                  "[data-ui--toast-message-text-value^='Muitas tentativas de login.']"
  end
end
