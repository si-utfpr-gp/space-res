require "application_system_test_case"
require "support/helpers/side_menu_assertions"

class CollapsibleSidebarTest < ApplicationSystemTestCase
  include SideMenuAssertions

  setup do
    sign_in_as create(:user, :responsible)
    visit users_root_path
  end

  test "the button collapses the menu to its icons" do
    assert_menu_expanded

    click_on "Recolher menu"

    assert_menu_collapsed
    assert_selector "#users-sidebar nav a svg", count: 3
  end

  test "the button expands the menu back" do
    click_on "Recolher menu"
    click_on "Expandir menu"

    assert_menu_expanded
  end

  # sign_in_as fixes the cookies the server sees, and Rack keeps them in the same shared hash. Without
  # both, the server reads the cookies of the browser, and this one does not reach the next tests.
  test "the menu stays collapsed on the next page" do
    sign_in_with_the_form create(:user, :responsible)
    click_on "Recolher menu"
    find("#users-sidebar a[href='/users/received_requests']").click

    assert_selector "main h1", text: "Solicitações recebidas"
    assert_menu_collapsed
  end

  private

    def sign_in_with_the_form(user)
      sign_out
      %w[ action_dispatch.cookies rack.request.cookie_hash rack.request.cookie_string ].each do |key|
        Rails.application.env_config.delete(key)
      end
      visit new_session_path
      fill_in :email_address, with: user.email_address
      fill_in :password, with: "password"
      click_on I18n.t("sessions.actions.access_dashboard")
      assert_current_path users_root_path
    end
end
