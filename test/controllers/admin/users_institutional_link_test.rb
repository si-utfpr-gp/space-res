require "test_helper"

class Admin::UsersInstitutionalLinkTest < ActionDispatch::IntegrationTest
  setup do
    sign_in create(:user, :admin)
  end

  test "sets each institutional link" do
    %w[ student faculty staff ].each do |link|
      user = create(:user)

      patch admin_user_path(user), params: { user: { institutional_link: link } }

      assert_redirected_to edit_admin_user_path(user)
      assert_equal link, user.reload.institutional_link
    end
  end

  test "offers the three links besides the option of not telling, which is the initial one" do
    get edit_admin_user_path(create(:user))

    assert_equal [ "Não informado", "Discente", "Docente", "Técnico-administrativo" ],
                 css_select("select[name='user[institutional_link]'] option").map { |option| option.text.strip }
    assert_select "select[name='user[institutional_link]'] option[selected]", count: 0
    assert_no_match(/translation missing/i, response.body)
  end

  test "shows the current link selected" do
    get edit_admin_user_path(create(:user, institutional_link: "faculty"))

    assert_select "select[name='user[institutional_link]'] option[selected]", text: "Docente"
  end

  test "rejects a link that does not exist and tells why" do
    user = create(:user, institutional_link: "staff")

    patch admin_user_path(user), params: { user: { institutional_link: "visitor" } }

    assert_response :unprocessable_content
    assert_select "p", text: "Selecione um dos vínculos da lista."
    assert user.reload.staff?
  end
end
