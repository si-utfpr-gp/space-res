require "application_system_test_case"

class ManageBuildingsTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    @guarapuava = create(:campus, name: "Guarapuava")
  end

  test "admin creates, edits and deletes a building of the campus" do
    visit admin_campus_path(@guarapuava)
    within("#buildings_summary") { click_on "Ver todos" }

    click_on "Novo bloco"
    assert_no_field "Campus"
    fill_in "Nome", with: "Bloco R"
    click_on "Salvar"

    assert_flash_message "Bloco cadastrado com sucesso."
    assert_current_path admin_campus_buildings_path(@guarapuava)
    assert_selector "tbody tr", text: "Bloco R"
    assert_no_selector "thead th", text: "Campus"

    within("tbody tr", text: "Bloco R") { click_on "Editar" }
    fill_in "Nome", with: "Bloco S"
    click_on "Salvar"

    assert_flash_message "Bloco atualizado com sucesso."
    assert_field "Nome", with: "Bloco S"
    visit admin_campus_buildings_path(@guarapuava)

    within("tbody tr", text: "Bloco S") { click_on "Excluir" }
    within("dialog", text: "Excluir o bloco Bloco S?") { click_on "Excluir" }

    assert_flash_message "Bloco excluído com sucesso."
    assert_text "Nenhum bloco cadastrado."
  end

  test "lists only the buildings of the campus" do
    create(:building, campus: @guarapuava, name: "Bloco R")
    create(:building, campus: create(:campus, name: "Pato Branco"), name: "Bloco V")
    visit admin_campus_buildings_path(@guarapuava)

    assert_selector "tbody tr", text: "Bloco R"
    assert_no_text "Bloco V"
  end

  test "admin registers a building from the campus summary" do
    visit admin_campus_path(@guarapuava)

    within("#buildings_summary") { click_on "Cadastrar" }
    fill_in "Nome", with: "Bloco R"
    click_on "Salvar"

    assert_flash_message "Bloco cadastrado com sucesso."
    assert_selector "tbody tr", text: "Bloco R"
  end

  test "keeps the building when the deletion is not confirmed, and asks again" do
    create(:building, campus: @guarapuava, name: "Bloco R")
    visit admin_campus_buildings_path(@guarapuava)

    2.times do
      click_on "Excluir"
      within("dialog") { click_on "Cancelar" }
      assert_no_selector "dialog"
    end

    click_on "Excluir"
    assert_selector "dialog"
    send_keys :escape

    assert_no_selector "dialog"
    assert_equal "Excluir", page.evaluate_script("document.activeElement.innerText.trim()")
    assert_selector "tbody tr", text: "Bloco R"
  end

  test "admin sees and deletes the spaces and subspaces of a building" do
    building = create(:building, campus: @guarapuava, name: "Bloco C")
    laboratory = create(:space, campus: @guarapuava, building: building, name: "Laboratório C1")
    create(:space, parent: laboratory, campus: @guarapuava, name: "Estação 1")
    visit admin_campus_buildings_path(@guarapuava)

    click_on "Excluir"
    within "dialog" do
      assert_text "Também serão excluídos 1 ambiente e 1 subambiente:"
      assert_text "Laboratório C1"
      assert_text "Estação 1"
      click_on "Excluir"
    end

    assert_flash_message "Bloco excluído com sucesso, com 1 ambiente e 1 subambiente."
    assert_text "Nenhum bloco cadastrado."
  end

  test "shows the sign in when the session ended before opening the modal" do
    create(:building, campus: @guarapuava)
    visit admin_campus_buildings_path(@guarapuava)
    Session.delete_all

    click_on "Excluir"

    assert_current_path new_session_path
  end

  test "tells that the access was denied when the role was revoked before opening the modal" do
    create(:building, campus: @guarapuava)
    visit admin_campus_buildings_path(@guarapuava)
    User.update_all(role: "user")

    click_on "Excluir"

    assert_text I18n.t("shared.forbidden.title")
  end

  test "shows the error when the name is blank" do
    visit new_admin_campus_building_path(@guarapuava)

    click_on "Salvar"

    assert_text "Informe o nome do bloco."
  end

  test "shows the error when the name is already taken in the campus" do
    create(:building, campus: @guarapuava, name: "Bloco R")
    visit new_admin_campus_building_path(@guarapuava)

    fill_in "Nome", with: "bloco r"
    click_on "Salvar"

    assert_text "Já existe um bloco com este nome."
    assert_field "Nome", with: "bloco r"
  end

  test "explains why a building with history cannot be deleted" do
    building = create(:building, campus: @guarapuava, name: "Bloco B")
    create(:reservation_request, space: create(:space, campus: @guarapuava, building: building))
    visit admin_campus_buildings_path(@guarapuava)

    reason = "Não pode ser excluído: tem ambientes com histórico de solicitações ou ocupações."
    assert_no_text reason

    find_button("Excluir").hover
    assert_text reason
    find("h1").hover
    assert_no_text reason

    click_on "Excluir"
    find("h1").hover
    assert_text reason
    assert_no_selector "dialog"
  end
end
