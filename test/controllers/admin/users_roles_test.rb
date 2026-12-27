require "test_helper"

class Admin::UsersRolesTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create(:user, :admin)
    sign_in @admin
  end

  { "user" => %w[ responsible admin ], "responsible" => %w[ user admin ], "admin" => %w[ user responsible ] }.each do |from, targets|
    targets.each do |to|
      test "changes the role from #{from} to #{to}" do
        user = create(:user, role: from)

        patch admin_user_path(user), params: { user: { role: to } }

        assert_redirected_to edit_admin_user_path(user)
        assert_equal to, user.reload.role
        assert_equal [ @admin ], AuditLog.where(auditable: user).map(&:user).uniq
      end
    end
  end

  test "shows why the last administrator cannot be revoked" do
    patch admin_user_path(@admin), params: { user: { role: "user" } }

    assert_response :unprocessable_content
    assert_select "p", text: "Este é o último administrador do sistema. Atribua o perfil de administrador a outra pessoa antes."
    assert @admin.reload.admin?
  end

  test "an administrator who revokes their own role goes to the dashboard and loses the administrative area" do
    create(:user, :admin)

    patch admin_user_path(@admin), params: { user: { role: "user" } }

    assert_redirected_to users_root_path
    get admin_users_path
    assert_response :forbidden
  end

  test "rejects a role that does not exist" do
    user = create(:user)

    patch admin_user_path(user), params: { user: { role: "guest" } }

    assert_response :unprocessable_content
    assert user.reload.user?
  end

  test "offers the three roles with the current one selected" do
    get edit_admin_user_path(create(:user, :responsible))

    assert_equal [ "Usuário comum", "Responsável", "Administrador" ],
                 css_select("select[name='user[role]'] option").map { |option| option.text.strip }
    assert_select "select[name='user[role]'] option[selected]", text: "Responsável"
    assert_no_match(/translation missing/i, response.body)
  end

  test "the list tells who is responsible and who is an administrator" do
    responsible = create(:user, :responsible, name: "Rui Lima")
    user = create(:user, name: "Ana Lima")

    get admin_users_path

    assert_select "##{dom_id(@admin)} span", text: "Administrador"
    assert_select "##{dom_id(responsible)} span", text: "Responsável"
    assert_select "##{dom_id(user)} td:first-child span", count: 1
  end
end
