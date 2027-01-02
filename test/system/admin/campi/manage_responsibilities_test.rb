require "application_system_test_case"

class ManageResponsibilitiesTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    create(:user, :responsible, name: "Rita Lima", email_address: "rita.lima.dos.santos.pereira@professores.example.com")
    @space = create(:space, :complete, name: "Laboratório")
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  test "admin links and unlinks a responsible user" do
    link_and_unlink
  end

  # 320 CSS px is the width WCAG 1.4.10 (Reflow) requires to work without horizontal scrolling.
  test "admin does the same on a phone, without horizontal scrolling" do
    page.current_window.resize_to(320, 640)

    link_and_unlink do
      assert_operator page.evaluate_script("document.documentElement.scrollWidth"), :<=, page.evaluate_script("document.documentElement.clientWidth")
      assert_operator find_button("Desvincular Rita Lima", enable_aria_label: true).rect.height, :>=, 44
    end
  end

  private

    def link_and_unlink
      visit admin_campus_space_path(@space.campus, @space)
      assert_text "Sem responsável ativo."

      click_on "Vincular responsável"
      within "dialog" do
        click_on "Vincular"
        find("option", text: "Rita Lima").select_option
        click_on "Vincular"
      end

      assert_flash_message "Responsável vinculado com sucesso."
      assert_no_selector "dialog"
      assert_selector "#responsibilities li", text: "Rita Lima"
      assert_no_text "Sem responsável ativo."
      yield if block_given?

      accept_confirm(/O ambiente fica sem responsável ativo/) { within("#responsibilities") { click_button "Desvincular Rita Lima", enable_aria_label: true } }

      assert_flash_message "Responsável desvinculado com sucesso."
      assert_no_selector "#responsibilities li"
    end
end
