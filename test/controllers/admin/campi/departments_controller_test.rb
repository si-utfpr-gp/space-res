require "test_helper"
require "support/helpers/breadcrumb_assertions"

class Admin::Campi::DepartmentsControllerTest < ActionDispatch::IntegrationTest
  include BreadcrumbAssertions

  setup do
    sign_in create(:user, :admin)
    @guarapuava = create(:campus, name: "Guarapuava")
    @pato_branco = create(:campus, name: "Pato Branco")
  end

  test "lists only the departments of the campus, ordered by name" do
    create(:department, campus: @pato_branco, name: "Assessoria de Comunicação")
    create(:department, campus: @guarapuava, name: "Núcleo de Apoio ao Ensino")
    create(:department, campus: @guarapuava, name: "Biblioteca")
    create(:department, campus: @guarapuava, name: "Coordenação de Gestão de Recursos Humanos")

    get admin_campus_departments_path(@guarapuava)

    assert_response :success
    assert_equal [ "Biblioteca", "Coordenação de Gestão de Recursos Humanos", "Núcleo de Apoio ao Ensino" ],
                 listed_department_names
    assert_select "th", text: "Campus", count: 0
    assert_select "a[href='#{new_admin_campus_department_path(@guarapuava)}']", text: "Novo departamento"
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows the list title, subtitle, breadcrumbs and the campus menu" do
    get admin_campus_departments_path(@guarapuava)

    assert_select "main h1", count: 1, text: "Departamentos"
    assert_select "header p", text: "Gerencie os departamentos do campus Guarapuava, que respondem pelos espaços e liberam as reservas."
    assert_breadcrumbs(campus_breadcrumbs, current: "Departamentos")
    assert_select "aside nav[aria-label='Menu do campus'] a.active[aria-current='page']", text: /Departamentos/
  end

  test "opens another campus on its departments from the campus selector" do
    get admin_campus_departments_path(@guarapuava)

    assert_select "aside details a[href='#{admin_campus_departments_path(@pato_branco)}']", text: "Pato Branco"
  end

  test "shows a message when the campus has no departments" do
    create(:department, campus: @pato_branco)

    get admin_campus_departments_path(@guarapuava)

    assert_response :success
    assert_select "p", text: "Nenhum departamento cadastrado neste campus."
    assert_select "table", count: 0
  end

  test "links each department to its edit page" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")

    get admin_campus_departments_path(@guarapuava)

    assert_select "##{dom_id(department)} a[href='#{edit_admin_campus_department_path(@guarapuava, department)}']", text: "Editar"
  end

  test "shows the new department form with the name only" do
    get new_admin_campus_department_path(@guarapuava)

    assert_response :success
    assert_select "main h1", count: 1, text: "Novo departamento"
    assert_select "header p", text: "Preencha as informações do novo departamento do campus Guarapuava."
    assert_breadcrumbs(departments_breadcrumbs, current: "Novo")
    assert_select "form[action='#{admin_campus_departments_path(@guarapuava)}']" do
      assert_select "select", count: 0
      assert_select "input[name='department[name]'][placeholder='Ex.: Departamento Acadêmico de Engenharia']"
      assert_select "a[href='#{admin_campus_departments_path(@guarapuava)}']", text: "Cancelar"
    end
    assert_select "aside nav[aria-label='Menu do campus'] a[aria-current='page']", text: /Departamentos/
    assert_no_match(/translation missing/i, response.body)
  end

  test "creates a department in the campus of the URL and shows a confirmation" do
    assert_difference("@guarapuava.departments.count", 1) do
      post admin_campus_departments_path(@guarapuava), params: { department: { name: "  Departamento   de Educação " } }
    end

    assert_redirected_to admin_campus_departments_path(@guarapuava)
    follow_redirect!
    assert_success_toast "Departamento cadastrado com sucesso."
    assert_equal [ "Departamento de Educação" ], listed_department_names
  end

  test "ignores a campus sent with a new department" do
    post admin_campus_departments_path(@guarapuava), params: { department: { campus_id: @pato_branco.id, name: "Biblioteca" } }

    assert_equal @guarapuava, Department.find_by!(name: "Biblioteca").campus
    assert_empty @pato_branco.departments
  end

  test "rejects a department without a name" do
    assert_no_difference("Department.count") do
      post admin_campus_departments_path(@guarapuava), params: { department: { name: "" } }
    end

    assert_response :unprocessable_content
    assert_select "main h1", text: "Novo departamento"
    assert_breadcrumbs(departments_breadcrumbs, current: "Novo")
    assert_select "p", text: "Informe o nome do departamento."
  end

  test "rejects a name already taken in the same campus" do
    create(:department, campus: @guarapuava, name: "Biblioteca")

    assert_no_difference("Department.count") do
      post admin_campus_departments_path(@guarapuava), params: { department: { name: "BIBLIOTECA" } }
    end

    assert_response :unprocessable_content
    assert_select "input[name='department[name]'][value='BIBLIOTECA']"
    assert_select "p", text: "Já existe um departamento com este nome neste campus."
  end

  test "accepts the name of a department of another campus" do
    create(:department, campus: @guarapuava, name: "Biblioteca")

    assert_difference("@pato_branco.departments.count", 1) do
      post admin_campus_departments_path(@pato_branco), params: { department: { name: "BIBLIOTECA" } }
    end

    assert_redirected_to admin_campus_departments_path(@pato_branco)
  end

  test "shows the edit form with the current name" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")

    get edit_admin_campus_department_path(@guarapuava, department)

    assert_response :success
    assert_select "main h1", count: 1, text: "Editar departamento"
    assert_select "header p", text: "Altere as informações do departamento do campus Guarapuava."
    assert_breadcrumbs(departments_breadcrumbs, current: "Editar")
    assert_select "form[action='#{admin_campus_department_path(@guarapuava, department)}']" do
      assert_select "select", count: 0
      assert_select "input[name='department[name]'][value='Biblioteca']"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "updates a department and shows a confirmation" do
    department = create(:department, campus: @guarapuava, name: "Departamento de Educação")

    patch admin_campus_department_path(@guarapuava, department), params: { department: { name: "Departamento de Extensão" } }

    assert_redirected_to admin_campus_departments_path(@guarapuava)
    assert_equal "Departamento de Extensão", department.reload.name
    follow_redirect!
    assert_success_toast "Departamento atualizado com sucesso."
  end

  test "keeps the department in its campus when another campus is sent" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")

    patch admin_campus_department_path(@guarapuava, department),
          params: { department: { campus_id: @pato_branco.id, name: "Biblioteca Central" } }

    assert_redirected_to admin_campus_departments_path(@guarapuava)
    assert_equal [ @guarapuava, "Biblioteca Central" ], [ department.reload.campus, department.name ]
  end

  test "rejects renaming a department to a name taken in its campus" do
    create(:department, campus: @guarapuava, name: "Biblioteca")
    department = create(:department, campus: @guarapuava, name: "Departamento de Educação")

    patch admin_campus_department_path(@guarapuava, department), params: { department: { name: "BIBLIOTECA" } }

    assert_response :unprocessable_content
    assert_select "main h1", text: "Editar departamento"
    assert_breadcrumbs(departments_breadcrumbs, current: "Editar")
    assert_select "p", text: "Já existe um departamento com este nome neste campus."
    assert_equal "Departamento de Educação", department.reload.name
  end

  test "asks for confirmation before deleting a department" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")

    get admin_campus_departments_path(@guarapuava)

    assert_select "##{dom_id(department)} form[action='#{admin_campus_department_path(@guarapuava, department)}']" \
                  "[data-turbo-confirm='Excluir o departamento Biblioteca?']" do
      assert_select "input[name='_method'][value='delete']"
      assert_select "button", text: "Excluir"
    end
  end

  test "deletes a department and shows a confirmation" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")

    assert_difference("Department.count", -1) do
      delete admin_campus_department_path(@guarapuava, department)
    end

    assert_response :see_other
    assert_redirected_to admin_campus_departments_path(@guarapuava)
    follow_redirect!
    assert_success_toast "Departamento excluído com sucesso."
    assert_select "p", text: "Nenhum departamento cadastrado neste campus."
  end

  test "refuses to delete a department that has users and explains why" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")
    create(:user, department: department)

    assert_no_difference("Department.count") do
      delete admin_campus_department_path(@guarapuava, department)
    end

    assert_response :see_other
    assert_redirected_to admin_campus_departments_path(@guarapuava)
    follow_redirect!
    assert_alert_toast "Não é possível excluir o departamento porque ele tem usuários vinculados. Troque ou remova o departamento desses usuários antes."
    assert_equal [ "Biblioteca" ], listed_department_names
  end

  test "refuses to delete a department that answers for spaces and tells the next step" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")
    create(:space, department: department)

    assert_no_difference([ "Department.count", "Space.count" ]) do
      delete admin_campus_department_path(@guarapuava, department)
    end

    assert_redirected_to admin_campus_departments_path(@guarapuava)
    follow_redirect!
    assert_alert_toast "Não é possível excluir o departamento porque ele tem espaços vinculados. Troque ou remova o departamento desses espaços antes."
    assert_equal [ "Biblioteca" ], listed_department_names
  end

  test "deletes a department after its last user is unlinked" do
    department = create(:department, campus: @guarapuava, name: "Biblioteca")
    user = create(:user, department: department)
    patch admin_user_path(user), params: { user: { department_id: "" } }

    assert_difference("Department.count", -1) do
      delete admin_campus_department_path(@guarapuava, department)
    end

    assert_redirected_to admin_campus_departments_path(@guarapuava)
  end

  test "does not find a department of another campus through this campus" do
    department = create(:department, campus: @pato_branco, name: "Biblioteca")

    get edit_admin_campus_department_path(@guarapuava, department)
    assert_response :not_found

    patch admin_campus_department_path(@guarapuava, department), params: { department: { name: "Arquivo" } }
    assert_response :not_found

    delete admin_campus_department_path(@guarapuava, department)
    assert_response :not_found

    assert_equal [ @pato_branco, "Biblioteca" ], [ department.reload.campus, department.name ]
  end

  test "responds not found for a department or campus that does not exist" do
    [ edit_admin_campus_department_path(@guarapuava, id: 0), admin_campus_departments_path(campus_id: 0) ].each do |path|
      get path

      assert_response :not_found, path
    end
  end

  private

    def campus_breadcrumbs
      { "Dashboard" => users_root_path, "Área administrativa" => admin_root_path, "Guarapuava" => admin_campus_path(@guarapuava) }
    end

    def departments_breadcrumbs
      campus_breadcrumbs.merge("Departamentos" => admin_campus_departments_path(@guarapuava))
    end

    def listed_department_names
      css_select("tbody tr td:first-child").map { |cell| cell.text.strip }
    end

    def assert_success_toast(message)
      assert_select "[data-controller='ui--toast'][data-ui--toast-message-type-value='success']" \
                    "[data-ui--toast-message-text-value='#{message}']"
    end

    def assert_alert_toast(message)
      assert_select "[data-controller='ui--toast'][data-ui--toast-message-type-value='alert']" \
                    "[data-ui--toast-message-text-value='#{message}']"
    end
end
