require "test_helper"

class Admin::Campi::Buildings::DeactivationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create(:user, :admin)
    sign_in @admin
    @campus = create(:campus)
    @building = create(:building, campus: @campus, name: "Bloco B")
  end

  test "asks for confirmation in the modal" do
    get new_admin_campus_building_deactivation_path(@campus, @building), headers: { "Turbo-Frame" => "modal" }

    assert_response :success
    assert_select "turbo-frame#modal", count: 1
    assert_select "turbo-frame#modal dialog" do
      assert_select "h2", text: "Inativar o bloco Bloco B?"
      assert_select "p", text: "Ele não poderá receber novos ambientes até ser reativado."
      assert_select "form[action='#{admin_campus_building_deactivation_path(@campus, @building)}'][data-turbo-frame='_top'] button", text: "Inativar"
      assert_select "button[type='button']", text: "Cancelar"
    end
    assert_no_match(/translation missing/i, response.body)
  end

  test "sends a confirmation opened outside the modal to the list" do
    get new_admin_campus_building_deactivation_path(@campus, @building)

    assert_redirected_to admin_campus_buildings_path(@campus)
  end

  test "deactivates a building" do
    post admin_campus_building_deactivation_path(@campus, @building)

    assert_response :see_other
    assert_redirected_to admin_campus_buildings_path(@campus)
    assert @building.reload.inactive?
    assert_equal @admin, AuditLog.sole.user
    follow_redirect!
    assert_toast :success, "Bloco inativado com sucesso."
  end

  test "refuses a building with active spaces and tells why" do
    create(:space, campus: @campus, building: @building)

    post admin_campus_building_deactivation_path(@campus, @building)

    assert_redirected_to admin_campus_buildings_path(@campus)
    assert @building.reload.active?
    follow_redirect!
    assert_toast :alert, "Não é possível inativar o bloco porque ele tem ambientes ativos. " \
                         "Inative os ambientes ou mova-os para outro bloco antes."
  end

  test "reactivates a building" do
    @building.update!(status: :inactive)

    delete admin_campus_building_deactivation_path(@campus, @building)

    assert_response :see_other
    assert @building.reload.active?
    follow_redirect!
    assert_toast :success, "Bloco reativado com sucesso."
  end

  test "does not find a building of another campus" do
    other = create(:building)

    post admin_campus_building_deactivation_path(@campus, other)

    assert_response :not_found
    assert other.reload.active?
  end

  private

    def assert_toast(type, message)
      assert_select "[data-ui--toast-message-type-value='#{type}'][data-ui--toast-message-text-value='#{message}']"
    end
end
