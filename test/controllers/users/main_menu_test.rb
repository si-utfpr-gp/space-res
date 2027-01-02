require "test_helper"

class Users::MainMenuTest < ActionDispatch::IntegrationTest
  REQUESTS = "aside nav a[href='/users/received_requests']".freeze
  ADMINISTRATION = "aside nav a[href^='/admin']".freeze

  test "shows regular users neither the received requests nor the administration" do
    sign_in create(:user)

    get users_root_path

    assert_select "aside nav a", count: 2
    assert_select REQUESTS, count: 0
    assert_select ADMINISTRATION, count: 0
  end

  test "shows responsible users the received requests but not the administration" do
    sign_in create(:user, :responsible)

    get users_root_path

    assert_select REQUESTS, text: "Solicitações recebidas"
    assert_select ADMINISTRATION, count: 0
  end

  test "shows administrators a single menu, the same on every page" do
    campus = create(:campus, name: "Guarapuava")
    sign_in create(:user, :admin)

    { users_root_path => "Dashboard", admin_campus_path(campus) => "Visão geral", admin_campus_spaces_path(campus) => "Ambientes",
      admin_campus_buildings_path(campus) => "Blocos", new_admin_campus_department_path(campus) => "Departamentos",
      admin_users_path => "Usuários", admin_usage_terms_path => "Termos de uso" }.each do |path, current|
      get path

      assert_equal [ "Dashboard", "Minhas reservas", "Solicitações recebidas", "Visão geral", "Ambientes", "Blocos",
                     "Departamentos", "Horário institucional", "Usuários", "Termos de uso" ], menu_names, path
      assert_select "aside nav h2", text: "Administração"
      assert_select "aside nav a.active[aria-current='page']", { count: 1, text: current }, path
    end
  end

  test "never tells administrators which campus they are in" do
    campus = create(:campus, name: "Guarapuava")
    building = create(:building, campus:)
    department = create(:department, campus:)
    space = create(:space, campus:, building:, department:)
    user = create(:user, department:)
    sign_in create(:user, :admin)

    [ users_root_path, admin_campus_path(campus), admin_campus_spaces_path(campus), new_admin_campus_space_path(campus),
      admin_campus_space_path(campus, space), edit_admin_campus_space_path(campus, space),
      new_admin_campus_space_unavailability_path(campus, space), admin_campus_buildings_path(campus),
      new_admin_campus_building_path(campus), edit_admin_campus_building_path(campus, building),
      admin_campus_departments_path(campus), new_admin_campus_department_path(campus),
      edit_admin_campus_department_path(campus, department), admin_users_path, edit_admin_user_path(user),
      admin_usage_terms_path, new_admin_usage_term_path ].each do |path|
      get path

      assert_response :success, path
      assert_no_match(/Guarapuava|campus|campi|Área administrativa/i, css_select("title, body").map(&:text).join(" "), path)
    end
  end

  test "with several campi, the menu is the one of the chosen campus" do
    create(:campus, name: "Guarapuava")
    pato_branco = create(:campus, name: "Pato Branco")
    sign_in create(:user, :admin)

    get admin_campus_path(pato_branco)

    assert_select "aside nav a[href='#{admin_campus_spaces_path(pato_branco)}']", text: "Ambientes"
    assert_select "aside nav a", count: 10
  end

  private

    def menu_names
      css_select("aside nav a").map { |link| link.text.strip }
    end
end
