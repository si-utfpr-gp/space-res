require "test_helper"

class Admin::Campi::Buildings::DeletionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in create(:user, :admin)
    @campus = create(:campus)
    @building = create(:building, campus: @campus, name: "Bloco C")
  end

  test "asks a simple question for a building without spaces" do
    open_modal

    assert_select "turbo-frame#modal", count: 1
    assert_select "turbo-frame#modal dialog" do
      assert_select "h2", text: "Excluir o bloco Bloco C?"
      assert_select "p", text: "Esta ação não pode ser desfeita."
      assert_select "li", count: 0
      assert_select "form[action='#{admin_campus_building_path(@campus, @building)}'][data-turbo-frame='_top'] button", text: "Excluir"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "lists the spaces and subspaces that will be deleted" do
    room = create(:space, :deactivated, campus: @campus, building: @building, name: "Sala C2")
    laboratory = create(:space, :deactivated, campus: @campus, building: @building, name: "Laboratório C1")
    stations = [ "Estação 2", "Estação 1" ].map { |name| create(:space, :deactivated, parent: laboratory, campus: @campus, name: name) }

    open_modal

    assert_select "p", text: "Também serão excluídos 2 ambientes e 2 subambientes:"
    assert_equal [ "Laboratório C1", "Sala C2" ], css_select("dialog li > [data-kind='space']").map { |item| item.text.strip }
    assert_equal [ "Estação 1", "Estação 2" ], css_select("dialog li li").map { |item| item.text.strip }
    assert_equal [ room, laboratory, *stations ].map { |space| space.id.to_s }.sort,
                 css_select("input[name='space_ids[]']").map { |input| input["value"] }.sort
  end

  test "tells spaces and subspaces apart by the icon" do
    laboratory = create(:space, campus: @campus, building: @building)
    create(:space, campus: @campus, building: @building)
    2.times { create(:space, parent: laboratory, campus: @campus) }

    open_modal

    space_icons, subspace_icons = %w[ space subspace ].map { |kind| css_select("dialog [data-kind='#{kind}'] svg path").map { |path| path["d"] } }
    assert_equal [ 2, 2 ], [ space_icons.size, subspace_icons.size ]
    assert_equal [ 1, 1 ], [ space_icons.uniq.size, subspace_icons.uniq.size ]
    assert_not_equal space_icons.first, subspace_icons.first
  end

  test "tells why when the building can no longer be deleted" do
    create(:reservation_request, space: create(:space, campus: @campus, building: @building))

    open_modal

    assert_select "dialog" do
      assert_select "p", text: "Não pode ser excluído: tem ambientes com histórico de solicitações ou ocupações."
      assert_select "button", count: 1, text: "Fechar"
      assert_select "form", count: 0
    end
  end

  test "sends a deletion opened outside the modal to the list" do
    get new_admin_campus_building_deletion_path(@campus, @building)

    assert_redirected_to admin_campus_buildings_path(@campus)
  end

  test "does not find a building of another campus" do
    get new_admin_campus_building_deletion_path(@campus, create(:building)), headers: { "Turbo-Frame" => "modal" }

    assert_response :not_found
  end

  private

    def open_modal
      get new_admin_campus_building_deletion_path(@campus, @building), headers: { "Turbo-Frame" => "modal" }
      assert_response :success
    end
end
