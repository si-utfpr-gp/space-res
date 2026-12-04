require "test_helper"
require "support/helpers/breadcrumb_assertions"

class Admin::Campi::DepartmentsControllerAccessTest < ActionDispatch::IntegrationTest
  include BreadcrumbAssertions

  setup do
    @campus = create(:campus, name: "Guarapuava")
    @department = create(:department, campus: @campus, name: "Biblioteca")
  end

  test "redirects visitors to sign in on every action" do
    each_departments_request do |method, path, params|
      public_send(method, path, params: params)

      assert_redirected_to new_session_path, "#{method.upcase} #{path}"
    end

    assert_departments_unchanged
  end

  test "denies regular users with forbidden on every action" do
    sign_in create(:user)

    each_departments_request do |method, path, params|
      public_send(method, path, params: params)

      assert_response :forbidden, "#{method.upcase} #{path}"
    end

    assert_departments_unchanged
  end

  test "hides the admin breadcrumbs and the campus menu from regular users" do
    sign_in create(:user)

    get edit_admin_campus_department_path(@campus, @department)

    assert_response :forbidden
    assert_no_breadcrumbs
    assert_select "aside nav[aria-label='Menu do campus']", count: 0
  end

  test "denies regular users before looking up the campus or the department" do
    sign_in create(:user)

    [ admin_campus_departments_path(campus_id: 0), edit_admin_campus_department_path(@campus, id: 0) ].each do |path|
      get path

      assert_response :forbidden, path
    end
  end

  test "denies a user who may not manage the campus in the URL" do
    sign_in create(:user, :admin)
    AdminPolicy.any_instance.stubs(:manage_campus?).with(@campus).returns(false)

    get admin_campus_departments_path(@campus)
    assert_response :forbidden

    patch admin_campus_department_path(@campus, @department), params: { department: { name: "Arquivo" } }
    assert_response :forbidden
    assert_departments_unchanged
  end

  private

    def each_departments_request(&)
      params = { department: { name: "Departamento de Educação" } }

      [
        [ :get, admin_campus_departments_path(@campus), {} ],
        [ :get, new_admin_campus_department_path(@campus), {} ],
        [ :post, admin_campus_departments_path(@campus), params ],
        [ :get, edit_admin_campus_department_path(@campus, @department), {} ],
        [ :patch, admin_campus_department_path(@campus, @department), params ],
        [ :delete, admin_campus_department_path(@campus, @department), {} ]
      ].each(&)
    end

    def assert_departments_unchanged
      assert_equal [ [ @campus.id, "Biblioteca" ] ], Department.pluck(:campus_id, :name)
    end
end
