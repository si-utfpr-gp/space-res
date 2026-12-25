require "application_system_test_case"

class ResponsibleUserMenuTest < ApplicationSystemTestCase
  test "a responsible user signs in and reaches the received requests from the menu" do
    user = create(:user, :responsible)
    visit new_session_path

    fill_in :email_address, with: user.email_address
    fill_in :password, with: "password"
    click_on I18n.t("sessions.actions.access_dashboard")
    click_on "Solicitações recebidas"

    assert_selector "main h1", text: "Solicitações recebidas"
  end
end
