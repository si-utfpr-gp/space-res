require "application_system_test_case"

class ManageBuildingsOnPhoneTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    @campus = create(:campus, name: "Campo Mourão")
    page.current_window.resize_to(320, 640)
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  # 320 CSS px is the width WCAG 1.4.10 (Reflow) requires to work without horizontal scrolling.
  test "fits the buildings list on a 320px wide screen" do
    create(:building, campus: @campus, name: "Bloco Química")
    visit admin_campus_buildings_path(@campus)

    within("tbody tr", text: "Bloco Química") do
      assert_link "Editar"
      assert_link "Inativar"
      assert_link "Excluir"
    end
    assert_operator page.evaluate_script("document.querySelector('table').getBoundingClientRect().right"),
                    :<=, page.evaluate_script("window.innerWidth")
  end

  test "admin deactivates and reactivates a building on a phone" do
    building = create(:building, campus: @campus, name: "Bloco B")
    space = create(:space, campus: @campus, building: building)
    visit admin_campus_buildings_path(@campus)

    deactivate_through_modal
    assert_flash_message "Não é possível inativar o bloco porque ele tem ambientes ativos."

    space.deactivate
    visit admin_campus_buildings_path(@campus)
    deactivate_through_modal
    assert_flash_message "Bloco inativado com sucesso."
    assert_text "Inativo"

    click_on "Reativar"
    assert_link "Inativar"
  end

  test "shows the whole reason of a blocked deletion on a phone" do
    building = create(:building, campus: @campus)
    create(:reservation_request, space: create(:space, campus: @campus, building: building))
    visit admin_campus_buildings_path(@campus)

    click_on "Excluir"

    tooltip = find("[role='tooltip']")
    assert_operator tooltip.rect.x, :>=, 0
    assert_operator tooltip.rect.x + tooltip.rect.width, :<=, page.evaluate_script("window.innerWidth")
    assert page.evaluate_script(<<~JS), "the top of the reason is cut"
      (() => {
        const tooltip = document.querySelector("[role='tooltip']"), box = tooltip.getBoundingClientRect()
        return tooltip.contains(document.elementFromPoint(box.x + box.width / 2, box.y + 2))
      })()
    JS
  end

  test "fits a deletion with many spaces on a phone" do
    building = create(:building, campus: @campus, name: "Bloco C")
    12.times { create(:space, :deactivated, campus: @campus, building: building) }
    visit admin_campus_buildings_path(@campus)
    assert_equal page.evaluate_script("document.documentElement.clientWidth"), page.evaluate_script("document.documentElement.scrollWidth")

    click_on "Excluir"
    within("dialog") do
      assert_operator find_button("Cancelar").rect.height, :>=, 44
      click_on "Cancelar"
    end
    assert_no_selector "dialog"

    click_on "Excluir"
    within("dialog") { click_on "Excluir" }
    assert_flash_message "Bloco excluído com sucesso, com 12 ambientes."
  end

  test "admin creates a building on a phone" do
    visit admin_campus_buildings_path(@campus)
    click_on "Novo bloco"

    assert_operator find_button("Salvar").rect.height, :>=, 44
    fill_in "Nome", with: "Bloco R"
    click_on "Salvar"

    assert_flash_message "Bloco cadastrado com sucesso."
    assert_selector "tbody tr", text: "Bloco R"
  end

  test "admin reaches the buildings through the menu on a phone" do
    visit admin_campus_path(@campus)

    click_on "Expandir menu"
    within("nav[aria-label='Menu principal']") { click_on "Blocos" }

    assert_current_path admin_campus_buildings_path(@campus)
    assert_selector "h1", text: "Blocos"
  end

  private

    def deactivate_through_modal
      click_on "Inativar"
      within("dialog") { click_on "Inativar" }
    end
end
