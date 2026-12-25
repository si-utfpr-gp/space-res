require "test_helper"
require "support/helpers/breadcrumb_assertions"

class Users::ReceivedRequestsControllerAccessTest < ActionDispatch::IntegrationTest
  include BreadcrumbAssertions

  PATH = "/users/received_requests".freeze

  test "denies regular users with forbidden" do
    sign_in create(:user)

    get PATH

    assert_response :forbidden
    assert_select "main h1", count: 1, text: "Acesso negado"
    assert_no_breadcrumbs
  end

  test "opens to responsible users" do
    sign_in create(:user, :responsible)

    get PATH

    assert_response :success
    assert_select "main h1", count: 1, text: "Solicitações recebidas"
    assert_select "main p", text: "A lista de solicitações ainda não está disponível."
    assert_breadcrumbs({ "Dashboard" => users_root_path }, current: "Solicitações recebidas")
    assert_no_match(/translation missing/i, response.body)
  end

  test "opens to administrators" do
    sign_in create(:user, :admin)

    get PATH

    assert_response :success
    assert_select "main h1", count: 1, text: "Solicitações recebidas"
  end
end
