require "application_system_test_case"
require "support/helpers/side_menu_assertions"

class SidebarMenuOnPhoneTest < ApplicationSystemTestCase
  include SideMenuAssertions

  setup do
    sign_in_as create(:user)
    page.current_window.resize_to(320, 640)
    visit users_root_path
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  # 44 × 44 CSS px is the target size recommended by WCAG 2.5.5 (Target Size).
  test "menu button has a 44 by 44 pixel touch target" do
    size = find_button("Expandir menu").native.size

    assert_operator size.width, :>=, 44
    assert_operator size.height, :>=, 44
  end

  test "menu button tells whether the menu is expanded" do
    assert_menu_collapsed

    click_on "Expandir menu"
    assert_menu_expanded

    click_on "Recolher menu"
    assert_menu_collapsed
  end

  test "the menu collapses after a tap outside it" do
    click_on "Expandir menu"
    assert_menu_expanded

    tap_outside_menu
    assert_menu_collapsed
  end

  test "the expanded menu keeps the page it covers out of keyboard reach" do
    assert_no_selector "main[inert]"

    click_on "Expandir menu"
    assert_selector "main[inert]"

    click_on "Recolher menu"
    assert_no_selector "main[inert]"
  end

  test "the menu expands once the screen is wide" do
    assert_menu_collapsed

    page.current_window.resize_to(1400, 1400)

    assert_menu_expanded
  end

  test "escape collapses the menu and returns focus to the menu button" do
    click_on "Expandir menu"
    find_link("Minhas reservas").send_keys(:escape)

    assert_menu_collapsed
    assert_equal find_button("Expandir menu"), page.active_element
  end

  private

    # The expanded menu covers the left 272 px of the screen; the backdrop covers the rest.
    def tap_outside_menu
      page.driver.browser.action.move_to_location(300, 420).click.perform
    end
end
