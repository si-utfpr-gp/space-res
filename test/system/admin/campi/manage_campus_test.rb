require "application_system_test_case"

class ManageCampusTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
  end

  test "admin registers the first campus and lands inside it" do
    visit admin_root_path

    click_on "Cadastrar campus"
    fill_in "Nome", with: "Pato Branco"
    click_on "Salvar"

    assert_flash_message "Campus cadastrado com sucesso."
    assert_selector "h1", text: "Visão geral"
    assert_no_text "Pato Branco"
  end

  test "admin goes through the whole administration by the menu" do
    create(:campus, name: "Guarapuava")
    visit admin_root_path

    [ "Ambientes", "Blocos", "Departamentos", "Usuários", "Termos de uso", "Visão geral" ].each do |section|
      within("nav[aria-label='Menu principal']") { click_on section }

      assert_selector "h1", text: section
      assert_selector "nav[aria-label='Menu principal'] a[aria-current='page']", text: section
    end
  end

  test "shows the counts of each campus on the entry and leads to the campus page" do
    campus = create(:campus, name: "Guarapuava")
    create(:building, campus:, name: "Bloco B")
    create(:space, :unavailable, campus:, name: "Sala 1")
    create(:campus, name: "Pato Branco")
    visit admin_root_path

    within("#campus_#{campus.id}") do
      assert_text "1 ambiente indisponível"
      click_on "Gerenciar Guarapuava"
    end

    assert_current_path admin_campus_path(campus)
    assert_selector "h1", text: "Visão geral"
    within("#spaces_summary") { assert_link "Ver todos" }
    within("#buildings_summary") { assert_link "Cadastrar" }
    within("#unavailable_spaces") { assert_link "Ver ambiente" }
  end

  test "shows the error when the name is already taken" do
    create(:campus, name: "Campo Mourão")
    visit new_admin_campus_path

    fill_in "Nome", with: "campo mourao"
    click_on "Salvar"

    assert_text "Já existe um campus cadastrado com este nome."
    assert_field "Nome", with: "campo mourao"
  end
end
