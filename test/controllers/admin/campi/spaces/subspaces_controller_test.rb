require "test_helper"

class Admin::Campi::Spaces::SubspacesControllerTest < ActionDispatch::IntegrationTest
  MODAL = { "Turbo-Frame" => "modal" }.freeze

  setup do
    @admin = create(:user, :admin)
    sign_in @admin
    @campus = create(:campus)
    @space = create(:space, :complete, campus: @campus, name: "Laboratório", min_advance_hours: 24, requires_supervision: true)
  end

  test "opens the form in the modal, starting with the rules of the space" do
    create(:space, parent: @space, campus: @campus, name: "Estação 1")

    get new_admin_campus_space_subspace_path(@campus, @space), headers: MODAL

    assert_response :success
    assert_select "turbo-frame#modal dialog" do
      assert_select "h2", text: "Adicionar subambientes"
      assert_select "p", text: "Ficam dentro do ambiente Laboratório e usam o bloco, a categoria e o termo de uso dele."
      assert_select "form#new_subspaces[action='#{admin_campus_space_subspaces_path(@campus, @space)}']" do
        assert_select "input[name='subspaces[quantity]'][value='1'][max='50']"
        assert_select "input[name='subspaces[min_advance_hours]'][value='24']"
        assert_select "input[type='checkbox'][name='subspaces[requires_supervision]'][checked]"
        assert_select "input[type='checkbox'][name='subspaces[requires_accompaniment]']:not([checked])"
      end
      assert_select "form#new_subspaces[data-admin--subspace-names-taken-value='[\"Estação 1\"]']"
      assert_select "button[type='submit'][form='new_subspaces']", text: "Adicionar"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "limits the name and the description in the modal" do
    get new_admin_campus_space_subspace_path(@campus, @space), headers: MODAL

    assert_select "input[name='subspaces[name]'][maxlength='50']"
    assert_select "textarea[name='subspaces[description]'][maxlength='255']"
    assert_select "form#new_subspaces", text: /A mesma para todos, com até 255 caracteres\./
  end

  test "sends the form opened outside the modal to the space" do
    get new_admin_campus_space_subspace_path(@campus, @space)

    assert_redirected_to admin_campus_space_path(@campus, @space)
  end

  test "creates the subspaces and refreshes the page of the space with a confirmation" do
    assert_difference("@space.subspaces.count", 4) { create_subspaces(quantity: "4") }

    assert_response :success
    assert_select "turbo-stream[action='refresh']:not([request-id])"
    assert_equal [ [ "space_created", @admin.id ] ] * 4, AuditLog.pluck(:action, :user_id)
    get admin_campus_space_path(@campus, @space)
    assert_select "[data-ui--toast-message-type-value='success'][data-ui--toast-message-text-value='4 subambientes cadastrados com sucesso.']"
  end

  test "shows the errors in the modal and keeps what was typed" do
    assert_no_difference("Space.count") { create_subspaces(quantity: "51", description: "Mesa com computador.") }

    assert_response :unprocessable_content
    assert_select "turbo-frame#modal dialog form" do
      assert_select ".subspaces_quantity p.text-red-600", text: "Informe uma quantidade de 1 a 50."
      assert_select "textarea[name='subspaces[description]']", text: "Mesa com computador."
    end
  end

  test "tells in the modal that the space was deactivated meanwhile" do
    @space.deactivate

    assert_no_difference("Space.count") { create_subspaces }

    assert_select "dialog [role='alert']", text: "O ambiente está desativado. Reative-o antes de adicionar subambientes."
  end

  test "ignores building, category, usage term and status sent directly" do
    create_subspaces(building_id: @space.building_id, category: "auditorium", usage_term_id: @space.usage_term_id, status: "deactivated")

    subspace = @space.subspaces.sole
    assert_equal [ nil, nil, nil, "available" ], [ subspace.building, subspace.category, subspace.usage_term, subspace.status ]
  end

  test "does not divide a subspace nor a space of another campus" do
    [ create(:space, parent: @space, campus: @campus), create(:space, :complete) ].each do |space|
      assert_no_difference("Space.count") { create_subspaces(space: space) }

      assert_response :not_found
    end
  end

  test "refuses visitors and regular users" do
    delete destroy_session_path
    assert_no_difference("Space.count") { create_subspaces }
    assert_redirected_to new_session_path

    sign_in create(:user)
    assert_no_difference("Space.count") { create_subspaces }
    assert_response :forbidden
    get new_admin_campus_space_subspace_path(@campus, @space), headers: MODAL
    assert_response :forbidden
  end

  private

    def create_subspaces(space: @space, **changes)
      post admin_campus_space_subspaces_path(@campus, space), headers: MODAL,
           params: { subspaces: { name: "Estação", quantity: "1", description: "Mesa.", min_advance_hours: "0" }.merge(changes) }
    end
end
