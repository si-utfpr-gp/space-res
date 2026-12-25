require "application_system_test_case"

class UserMenuTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, name: "Ana Souza")
    visit users_root_path
  end

  test "the button opens the menu, and escape closes it and returns focus to the button" do
    assert_user_menu_closed

    user_button.click
    assert_user_menu_open

    find_link("Meu perfil").send_keys(:escape)
    assert_user_menu_closed
    assert_equal user_button, page.active_element
  end

  test "a click outside closes the menu" do
    user_button.click
    assert_user_menu_open

    find("main h1").click
    assert_user_menu_closed
  end

  test "signing out ends the session and returns to the sign in page" do
    user_button.click
    click_on "Sair"

    assert_current_path new_session_path
    assert_equal 0, Session.count

    visit users_root_path
    assert_current_path new_session_path
  end

  private

    def user_button
      find_button("Olá, Ana Souza")
    end

    def assert_user_menu_open
      assert_selector "#user-menu-button[aria-expanded='true']"
      assert_selector "#user-menu", text: "Sair"
    end

    def assert_user_menu_closed
      assert_selector "#user-menu-button[aria-expanded='false']"
      assert_no_selector "#user-menu"
    end
end
