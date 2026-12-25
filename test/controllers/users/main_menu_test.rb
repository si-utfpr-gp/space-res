require "test_helper"

class Users::MainMenuTest < ActionDispatch::IntegrationTest
  REQUESTS = "aside nav a[href='/users/received_requests']".freeze
  ADMIN_AREA = "aside nav a[href='/admin']".freeze

  test "shows regular users neither the received requests nor the admin area" do
    sign_in create(:user)

    get users_root_path

    assert_select "aside nav a", count: 2
    assert_select REQUESTS, count: 0
    assert_select ADMIN_AREA, count: 0
  end

  test "shows responsible users the received requests but not the admin area" do
    sign_in create(:user, :responsible)

    get users_root_path

    assert_select REQUESTS, text: "Solicitações recebidas"
    assert_select ADMIN_AREA, count: 0
  end

  test "shows administrators the received requests and the admin area" do
    sign_in create(:user, :admin)

    get users_root_path

    assert_select REQUESTS, text: "Solicitações recebidas"
    assert_select ADMIN_AREA, text: "Área administrativa"
  end
end
