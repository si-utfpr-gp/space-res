require "application_system_test_case"

class ManageDepartmentsOnPhoneTest < ApplicationSystemTestCase
  LONGEST_NAME = "Núcleo de Acompanhamento Psicopedagógico e Assistência Estudantil".freeze

  setup do
    sign_in_as create(:user, :admin)
    @campus = create(:campus, name: "Campo Mourão")
    page.current_window.resize_to(320, 640)
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  # 320 CSS px is the width WCAG 1.4.10 (Reflow) requires to work without horizontal scrolling.
  test "fits a long department name on a 320px wide screen" do
    create(:department, campus: @campus, name: LONGEST_NAME)
    visit admin_campus_departments_path(@campus)

    within("tbody tr", text: LONGEST_NAME) do
      assert_link "Editar"
      assert_button "Excluir"
    end
    assert_operator page.evaluate_script("document.querySelector('table').getBoundingClientRect().right"),
                    :<=, page.evaluate_script("window.innerWidth")
    assert_no_horizontal_scroll
  end

  test "admin creates a department on a phone" do
    visit admin_campus_departments_path(@campus)
    click_on "Novo departamento"

    assert_operator find_button("Salvar").rect.height, :>=, 44
    fill_in "Nome", with: LONGEST_NAME
    assert_no_horizontal_scroll
    click_on "Salvar"

    assert_flash_message "Departamento cadastrado com sucesso."
    assert_selector "tbody tr", text: LONGEST_NAME
  end

  test "fits the departments summary of the campus overview on a 320px wide screen" do
    create(:department, campus: @campus, name: LONGEST_NAME)
    visit admin_campus_path(@campus)

    within("#departments_summary") do
      assert_text "Respondem pelos espaços e liberam as reservas."
      assert_operator find_link("Cadastrar").rect.height, :>=, 44
    end
    assert_no_horizontal_scroll
  end

  test "admin reaches the departments through the menu on a phone" do
    visit admin_campus_path(@campus)

    click_on "Menu de navegação", enable_aria_label: true
    within("nav[aria-label='Menu do campus']") { click_on "Departamentos" }

    assert_current_path admin_campus_departments_path(@campus)
    assert_selector "h1", text: "Departamentos"
  end

  private

    def assert_no_horizontal_scroll
      assert_operator page.evaluate_script("document.documentElement.scrollWidth"),
                      :<=, page.evaluate_script("window.innerWidth")
    end
end
