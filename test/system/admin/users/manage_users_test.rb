require "application_system_test_case"

class ManageUsersTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin, name: "Admin Demo")
    @guarapuava = create(:campus, name: "Guarapuava")
    create(:department, campus: @guarapuava, name: "Biblioteca")
    create(:department, campus: @guarapuava, name: "Departamento de Educação")
  end

  test "admin sets, changes and removes the department of a user" do
    create(:user, name: "Ana Lima")

    visit admin_users_path
    assert_selector "tbody tr", text: "Admin Demo"
    assert_selector "tbody tr", text: /Ana Lima.*Sem departamento/m

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select "Biblioteca", from: "Departamento"
    click_on "Salvar"

    assert_flash_message "Usuário atualizado com sucesso."
    assert_selector "option[selected]", text: "Biblioteca"
    select "Departamento de Educação", from: "Departamento"
    click_on "Salvar"

    assert_selector "option[selected]", text: "Departamento de Educação"
    select "Sem departamento", from: "Departamento"
    click_on "Salvar"

    assert_no_selector "#user_department_id option[selected]"
    visit admin_users_path
    assert_selector "tbody tr", text: /Ana Lima.*Sem departamento/m
  end

  test "admin assigns and revokes the role of a user" do
    create(:user, name: "Ana Lima")
    visit admin_users_path

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select "Responsável", from: "Perfil"
    click_on "Salvar"

    assert_flash_message "Usuário atualizado com sucesso."
    assert_selector "option[selected]", text: "Responsável"
    select "Usuário comum", from: "Perfil"
    click_on "Salvar"

    assert_selector "option[selected]", text: "Usuário comum"
    visit admin_users_path
    assert_selector "tbody tr", text: "Ana Lima"
    assert_no_selector "tbody tr", text: "Responsável"
  end

  test "admin tells the institutional link of a user" do
    create(:user, name: "Ana Lima")
    visit admin_users_path

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select "Discente", from: "Vínculo institucional"
    click_on "Salvar"

    assert_flash_message "Usuário atualizado com sucesso."
    assert_selector "option[selected]", text: "Discente"
  end

  test "admin cannot delete a department that has users" do
    create(:user, name: "Ana Lima", department: @guarapuava.departments.find_by!(name: "Biblioteca"))
    visit admin_campus_departments_path(@guarapuava)

    accept_confirm "Excluir o departamento Biblioteca?" do
      within("tbody tr", text: "Biblioteca") { click_on "Excluir" }
    end

    assert_flash_message "Não é possível excluir o departamento porque ele tem usuários vinculados. " \
                         "Troque ou remova o departamento desses usuários antes."
    assert_selector "tbody tr", text: "Biblioteca"
  end
end
