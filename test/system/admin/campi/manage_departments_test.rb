require "application_system_test_case"

class ManageDepartmentsTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    @guarapuava = create(:campus, name: "Guarapuava")
    @pato_branco = create(:campus, name: "Pato Branco")
  end

  test "admin creates, edits and deletes a department of the campus" do
    visit admin_campus_path(@guarapuava)
    within("#departments_summary") { click_on "Ver todos" }

    click_on "Novo departamento"
    assert_no_field "Campus"
    fill_in "Nome", with: "Departamento de Educação"
    click_on "Salvar"

    assert_flash_message "Departamento cadastrado com sucesso."
    assert_current_path admin_campus_departments_path(@guarapuava)
    assert_selector "tbody tr", text: "Departamento de Educação"
    assert_no_selector "thead th", text: "Campus"

    within("tbody tr", text: "Departamento de Educação") { click_on "Editar" }
    fill_in "Nome", with: "Departamento de Extensão"
    click_on "Salvar"

    assert_flash_message "Departamento atualizado com sucesso."
    assert_selector "tbody tr", text: "Departamento de Extensão"

    accept_confirm "Excluir o departamento Departamento de Extensão?" do
      within("tbody tr", text: "Departamento de Extensão") { click_on "Excluir" }
    end

    assert_flash_message "Departamento excluído com sucesso."
    assert_text "Nenhum departamento cadastrado neste campus."
  end

  test "admin registers a department from the campus summary and sees it counted" do
    visit admin_campus_path(@pato_branco)
    within("#departments_summary") do
      assert_text "Nenhum departamento cadastrado."
      click_on "Cadastrar"
    end

    fill_in "Nome", with: "Biblioteca"
    click_on "Salvar"

    assert_flash_message "Departamento cadastrado com sucesso."
    assert_selector "tbody tr", text: "Biblioteca"

    within("nav[aria-label='Menu do campus']") { click_on "Visão geral" }
    within("#departments_summary") do
      assert_text "1"
      assert_text "Respondem pelos espaços e liberam as reservas."
    end

    visit admin_root_path
    within("#campus_#{@pato_branco.id}") { assert_selector "dl div", text: /Departamentos\s+1/ }
  end

  test "lists only the departments of the campus and switches campus on the same section" do
    create(:department, campus: @guarapuava, name: "Biblioteca")
    create(:department, campus: @pato_branco, name: "Arquivo")
    visit admin_campus_departments_path(@guarapuava)

    within("nav[aria-label='Menu do campus']") { assert_selector "a[aria-current='page']", text: "Departamentos" }
    assert_selector "tbody tr", text: "Biblioteca"
    assert_no_text "Arquivo"

    find("#campus_selector summary").click
    within("#campus_selector") { click_on "Pato Branco" }

    assert_current_path admin_campus_departments_path(@pato_branco)
    assert_selector "tbody tr", text: "Arquivo"
    assert_no_text "Biblioteca"
  end

  test "accepts in one campus the name of a department of another campus" do
    create(:department, campus: @guarapuava, name: "Biblioteca")
    visit new_admin_campus_department_path(@pato_branco)

    fill_in "Nome", with: "BIBLIOTECA"
    click_on "Salvar"

    assert_flash_message "Departamento cadastrado com sucesso."
    assert_current_path admin_campus_departments_path(@pato_branco)
    assert_selector "tbody tr", text: "BIBLIOTECA"
  end

  test "keeps the department when the deletion is not confirmed" do
    create(:department, campus: @guarapuava, name: "Biblioteca")
    visit admin_campus_departments_path(@guarapuava)

    dismiss_confirm "Excluir o departamento Biblioteca?" do
      click_on "Excluir"
    end

    visit admin_campus_departments_path(@guarapuava)
    assert_selector "tbody tr", text: "Biblioteca"
  end

  test "shows the error when the name is already taken in the campus" do
    create(:department, campus: @guarapuava, name: "Departamento de Educação")
    visit new_admin_campus_department_path(@guarapuava)

    fill_in "Nome", with: "departamento de educacao"
    click_on "Salvar"

    assert_text "Já existe um departamento com este nome neste campus."
    assert_field "Nome", with: "departamento de educacao"
  end

  test "explains why a campus with departments cannot be deleted" do
    create(:department, campus: @pato_branco, name: "Biblioteca")
    visit admin_campus_path(@pato_branco)

    accept_confirm { click_on "Excluir campus" }

    assert_flash_message "Não é possível excluir o campus porque ele tem departamentos cadastrados. Exclua-os antes."
    assert_selector "h1", text: "Campus Pato Branco"
  end
end
