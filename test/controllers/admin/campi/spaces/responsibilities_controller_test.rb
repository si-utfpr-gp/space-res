require "test_helper"

class Admin::Campi::Spaces::ResponsibilitiesControllerTest < ActionDispatch::IntegrationTest
  MODAL = { "Turbo-Frame" => "modal" }.freeze

  setup do
    @admin = create(:user, :admin, name: "Ana")
    @rita = create(:user, :responsible, name: "Rita", email_address: "rita@example.com")
    sign_in @admin
    @campus = create(:campus)
    @space = create(:space, :complete, campus: @campus, name: "Laboratório")
  end

  test "the modal offers who has the role, with who is already linked checked and locked" do
    create(:user, name: "Comum")
    bia, caio = %w[ Bia Caio ].map { |name| create(:space_responsibility, space: @space, user: create(:user, :responsible, name: name)).user }
    caio.update!(role: :user)

    get new_admin_campus_space_responsibility_path(@campus, @space), headers: MODAL

    assert_response :success
    assert_equal [ "Ana", "Bia", "Caio", "Rita" ], css_select("dialog li[data-name]").pluck("data-name")
    assert_equal [ bia.id, caio.id ].map(&:to_s), css_select("dialog input[type='checkbox'][checked][disabled]").pluck("value")
    assert_select "dialog li[data-name='Bia']", text: /Já vinculado/
    assert_select "dialog input[type='checkbox']:not([disabled])[checked]", count: 0
    assert_no_match(/translation missing/i, response.body)
  end

  test "sends the form opened outside the modal to the space" do
    get new_admin_campus_space_responsibility_path(@campus, @space)

    assert_redirected_to admin_campus_space_path(@campus, @space)
  end

  test "links the chosen users, records the author and refreshes the page" do
    link @rita.id, @admin.id

    assert_response :success
    assert_select "turbo-stream[action='refresh']:not([request-id])"
    assert_equal [ @admin, @rita ], @space.responsibles.order(:name)
    assert_equal [ [ "responsible_linked", @admin.id ] ] * 2, AuditLog.pluck(:action, :user_id)
  end

  test "asks in the modal for at least one user" do
    link

    assert_response :unprocessable_content
    assert_select "turbo-frame#modal dialog [role='alert']", text: "Selecione ao menos uma pessoa."
  end

  test "tells who lost the role meanwhile and keeps the others checked" do
    link @rita.id, create(:user, name: "Davi").id

    assert_response :unprocessable_content
    assert_select "dialog [role='alert']", text: /Davi não tem mais o perfil/
    assert_select "dialog input[value='#{@rita.id}'][checked]"
    assert_empty @space.responsibles
  end

  test "unlinks a user and stays on the page of the space, even when asked twice" do
    responsibility = create(:space_responsibility, space: @space, user: @rita)

    2.times do
      delete admin_campus_space_responsibility_path(@campus, @space, responsibility)
      assert_redirected_to admin_campus_space_path(@campus, @space)
    end

    assert_empty @space.responsibles
    assert_equal [ [ "responsible_unlinked", @admin.id ] ], AuditLog.pluck(:action, :user_id)
  end

  test "does not unlink a responsible of another space" do
    other = create(:space_responsibility)

    delete admin_campus_space_responsibility_path(@campus, @space, other)

    assert SpaceResponsibility.exists?(other.id)
  end

  test "the page of the space marks who lost the role and warns that nobody is active" do
    create(:space_responsibility, space: @space, user: @rita)
    get admin_campus_space_path(@campus, @space)
    assert_select "#no_active_responsible", count: 0
    assert_select "#responsibilities form[data-turbo-confirm*='sem responsável ativo']"

    @rita.update!(role: :user)
    get admin_campus_space_path(@campus, @space)

    assert_select "#no_active_responsible"
    assert_select "#responsibilities li", text: /Rita.*Sem efeito/m
    assert_no_match(/translation missing/i, response.body)
  end

  test "a subspace shows those of its space, without actions, and is not linked itself" do
    subspace = create(:space, parent: @space, campus: @campus)
    create(:space_responsibility, space: @space, user: @rita)

    get admin_campus_space_path(@campus, subspace)

    assert_select "#responsibilities" do
      assert_select "li", text: /Rita/
      assert_select "a[href='#{admin_campus_space_path(@campus, @space)}']", text: "Laboratório"
      assert_select "form, a[data-turbo-frame='modal']", count: 0
    end
    link @admin.id, space: subspace
    assert_response :not_found
  end

  test "deletes a space that has a responsible user" do
    create(:space_responsibility, space: @space, user: @rita)

    assert_difference("Space.count", -1) { delete admin_campus_space_path(@campus, @space) }

    assert_redirected_to admin_campus_spaces_path(@campus)
  end

  test "refuses visitors, regular and responsible users" do
    responsibility = create(:space_responsibility, space: @space, user: @rita)
    delete destroy_session_path
    link @admin.id
    assert_redirected_to new_session_path

    [ create(:user), @rita ].each do |user|
      sign_in user
      link @admin.id
      assert_response :forbidden
      delete admin_campus_space_responsibility_path(@campus, @space, responsibility)
      assert_response :forbidden
    end
    assert_equal [ @rita ], @space.responsibles
  end

  private

    def link(*user_ids, space: @space)
      post admin_campus_space_responsibilities_path(@campus, space), headers: MODAL, params: { responsibility: { user_ids: [ "", *user_ids ] } }
    end
end
