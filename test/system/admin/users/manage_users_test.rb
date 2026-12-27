require "application_system_test_case"

class ManageUsersTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin, name: "Admin Demo")
    @guarapuava = create(:campus, name: "Guarapuava")
    create(:department, campus: @guarapuava, name: "Biblioteca")
    create(:department, campus: @guarapuava, name: "Departamento de Educação")
    create(:department, campus: create(:campus, name: "Pato Branco"), name: "Biblioteca")
  end

  test "admin sets, changes and removes the department of a user" do
    create(:user, name: "Ana Lima")

    visit admin_users_path
    assert_selector "tbody tr", text: "Admin Demo"
    assert_selector "tbody tr", text: /Ana Lima.*Sem departamento/m

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select_department "Biblioteca", of: "Pato Branco"
    click_on "Salvar"

    assert_flash_message "Usuário atualizado com sucesso."
    assert_selector "tbody tr", text: /Ana Lima.*Biblioteca \(Pato Branco\)/m

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    assert_selector "optgroup[label='Pato Branco'] option[selected]", text: "Biblioteca"
    select "Departamento de Educação", from: "Departamento"
    click_on "Salvar"

    assert_selector "tbody tr", text: /Ana Lima.*Departamento de Educação \(Guarapuava\)/m

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select "Sem departamento", from: "Departamento"
    click_on "Salvar"

    assert_selector "tbody tr", text: /Ana Lima.*Sem departamento/m
  end

  test "admin assigns and revokes the role of a user" do
    create(:user, name: "Ana Lima")
    visit admin_users_path

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select "Responsável", from: "Perfil"
    click_on "Salvar"

    assert_flash_message "Usuário atualizado com sucesso."
    assert_selector "tbody tr", text: /Ana Lima.*Responsável/m

    within("tbody tr", text: "Ana Lima") { click_on "Editar" }
    select "Usuário comum", from: "Perfil"
    click_on "Salvar"

    assert_selector "tbody tr", text: "Ana Lima"
    assert_no_selector "tbody tr", text: "Responsável"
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

  test "the department field groups the departments by campus" do
    visit edit_admin_user_path(create(:user))

    within("select#user_department_id") do
      assert_equal [ "Guarapuava", "Pato Branco" ], all("optgroup").map { |group| group[:label] }
      assert_equal [ "Biblioteca", "Departamento de Educação" ], all("optgroup[label='Guarapuava'] option").map(&:text)
    end
  end

  private

    # Two campi have a "Biblioteca", so the option is picked inside the group of its campus.
    def select_department(name, of:)
      find("select#user_department_id optgroup[label='#{of}'] option", text: name, exact_text: true).select_option
    end
end
