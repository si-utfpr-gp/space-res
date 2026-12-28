require "application_system_test_case"

class ManageSpacesTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    @guarapuava = create(:campus, name: "Guarapuava")
    @pato_branco = create(:campus, name: "Pato Branco")
    @bloco_b = create(:building, campus: @guarapuava, name: "Bloco B")
    create(:building, campus: @guarapuava, name: "Bloco C")
    create(:building, campus: @pato_branco, name: "Bloco V")
    create(:usage_term, title: "Termo do laboratório")
  end

  test "the fields stop at the maximum length and the space is saved" do
    visit new_admin_campus_space_path(@guarapuava)
    select "Bloco B", from: "Bloco"
    select "Laboratório", from: "Categoria"
    select "Termo do laboratório", from: "Termo de uso"
    find_field("Nome").send_keys("a" * 60)
    find_field("Descrição").send_keys("b" * 100, :enter, "b" * 200)

    assert_field "Nome", with: "a" * 50
    click_on "Salvar"

    assert_flash_message "Ambiente cadastrado com sucesso."
    assert_equal [ [ "a" * 50, "#{"b" * 100}\n#{"b" * 154}" ] ], Space.pluck(:name, :description)
  end

  test "admin registers a space, checks it, edits it and deletes it" do
    visit admin_campus_path(@guarapuava)
    within("#spaces_summary") { click_on "Cadastrar" }

    select "Bloco B", from: "Bloco"
    select "Laboratório", from: "Categoria"
    fill_in "Nome", with: "Laboratório B3"
    fill_in "Descrição", with: "20 computadores."
    select "Termo do laboratório", from: "Termo de uso"
    fill_in "Antecedência mínima (horas)", with: "24"
    check "Exige supervisão"
    click_on "Salvar"

    assert_flash_message "Ambiente cadastrado com sucesso."
    assert_selector "h1", text: "Laboratório B3"
    within("#space_details") do
      [ "Bloco B", "20 computadores.", "Termo do laboratório", "24 horas", "Exigida fora do horário institucional" ].each { |text| assert_text text }
    end

    click_on "Editar"
    fill_in "Nome", with: "Laboratório B4"
    click_on "Salvar"

    assert_flash_message "Ambiente atualizado com sucesso."
    assert_field "Nome", with: "Laboratório B4"
    visit admin_campus_spaces_path(@guarapuava)
    within("tbody tr", text: "Laboratório B4") do
      assert_text "Sem subambientes"
      click_on "Ver"
    end

    accept_confirm(/Excluir o ambiente Laboratório B4\?/) { click_on "Excluir" }

    assert_flash_message "Ambiente excluído com sucesso."
    assert_text "Nenhum ambiente cadastrado."
  end

  test "admin adds many subspaces at once and then edits only one" do
    space = create(:space, :complete, campus: @guarapuava, name: "Laboratório", min_advance_hours: 24)
    visit admin_campus_space_path(@guarapuava, space)

    click_on "Adicionar subambientes"
    within "dialog" do
      assert_text "Informe o nome e uma quantidade de 1 a 50."
      fill_in "Nome", with: "Estação"
      assert_text "Será criado: Estação."
      fill_in "Quantidade", with: "20"
      assert_text "Serão criados 20: de Estação 1 a Estação 20."
      assert_field "Antecedência mínima (horas)", with: "24"
      fill_in "Descrição", with: "Mesa com computador."
      click_on "Adicionar"
    end

    assert_flash_message "20 subambientes cadastrados com sucesso."
    assert_no_selector "dialog"
    assert_selector "#subspaces li", count: 20

    click_on "Adicionar subambientes"
    within "dialog" do
      fill_in "Nome", with: "estação"
      fill_in "Quantidade", with: "2"
      assert_text "Serão criados 2: de estação 21 a estação 22."
      click_on "Cancelar"
    end
    assert_no_selector "dialog"

    within("#subspaces") { click_on "Estação 7" }
    click_on "Editar"
    fill_in "Descrição", with: "Mesa com dois monitores."
    fill_in "Antecedência mínima (horas)", with: "48"
    click_on "Salvar"

    assert_flash_message "Subambiente atualizado com sucesso."
    assert_equal [ [ "Estação 7", "Mesa com dois monitores.", 48 ] ],
                 space.subspaces.where.not(description: "Mesa com computador.").pluck(:name, :description, :min_advance_hours)
  end

  test "keeps the modal open with the error when the subspaces are refused" do
    space = create(:space, :complete, campus: @guarapuava)
    create(:space, parent: space, campus: @guarapuava, name: "Bancada")
    visit admin_campus_space_path(@guarapuava, space)

    click_on "Adicionar subambientes"
    within "dialog" do
      fill_in "Nome", with: "Bancada"
      fill_in "Descrição", with: "Bancada de química."
      click_on "Adicionar"
    end

    within "dialog" do
      assert_text "Já existe um subambiente com este nome neste ambiente."
      assert_field "Descrição", with: "Bancada de química."
      fill_in "Nome", with: "Bancada nova"
      click_on "Adicionar"
    end
    assert_flash_message "Subambiente cadastrado com sucesso."
    assert_selector "#subspaces li", count: 2
  end

  test "the form offers only the buildings of the campus" do
    visit new_admin_campus_space_path(@guarapuava)

    assert_no_field "Campus"
    assert_equal [ "Selecione o bloco", "Bloco B", "Bloco C" ], building_options

    visit new_admin_campus_space_path(@pato_branco)

    assert_equal [ "Selecione o bloco", "Bloco V" ], building_options
  end

  test "keeps the chosen building when the form comes back with an error and when a space is edited" do
    visit new_admin_campus_space_path(@guarapuava)
    select "Bloco C", from: "Bloco"
    click_on "Salvar"

    assert_text "Informe o nome do ambiente."
    assert_select "Bloco", selected: "Bloco C"
    assert_equal [ "Selecione o bloco", "Bloco B", "Bloco C" ], building_options

    space = create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 1")
    visit edit_admin_campus_space_path(@guarapuava, space)

    assert_select "Bloco", selected: "Bloco B"
    assert_equal [ "Selecione o bloco", "Bloco B", "Bloco C" ], building_options
  end

  test "cancelling the form goes back to the spaces of the campus" do
    visit new_admin_campus_space_path(@guarapuava)

    click_on "Cancelar"

    assert_current_path admin_campus_spaces_path(@guarapuava)
    assert_selector "h1", text: "Ambientes"
  end

  test "admin marks a space as unavailable, changes the reason and makes it available again" do
    space = create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 1")
    visit admin_campus_space_path(@guarapuava, space)

    click_on "Marcar como indisponível"
    click_on "Salvar"
    assert_text "Informe o motivo da indisponibilidade."
    fill_in "Motivo", with: "Sala em reforma"
    click_on "Salvar"

    assert_flash_message "Ambiente marcado como indisponível."
    within("#space_status") do
      assert_text "Indisponível"
      assert_text "Motivo: Sala em reforma"
      click_on "Alterar motivo"
    end
    assert_field "Motivo", with: "Sala em reforma"
    fill_in "Motivo", with: "Sala em reforma até março"
    click_on "Salvar"

    assert_flash_message "Motivo da indisponibilidade alterado."
    assert_field "Motivo", with: "Sala em reforma até março"

    visit admin_campus_path(@guarapuava)
    within("#unavailable_spaces") do
      assert_text "Sala 1"
      assert_text "Motivo: Sala em reforma até março"
    end
    visit admin_campus_spaces_path(@guarapuava)
    within("tbody tr", text: "Sala 1") { assert_text "Indisponível" }

    visit admin_campus_space_path(@guarapuava, space)
    click_on "Tornar disponível"

    assert_flash_message "Ambiente disponível de novo."
    within("#space_status") do
      assert_text "Disponível"
      assert_no_text "Sala em reforma"
    end
  end

  test "admin reaches an unavailable space from the campus page" do
    space = create(:space, :unavailable, campus: @guarapuava, name: "Sala 1")
    visit admin_campus_path(@guarapuava)

    within("#unavailable_spaces") { click_on "Ver ambiente" }

    assert_current_path admin_campus_space_path(@guarapuava, space)
    assert_selector "h1", text: "Sala 1"
  end

  test "admin cancels marking a space as unavailable" do
    space = create(:space, campus: @guarapuava, name: "Sala 1")
    visit admin_campus_space_path(@guarapuava, space)

    click_on "Marcar como indisponível"
    fill_in "Motivo", with: "Sala em reforma"
    click_on "Cancelar"

    assert_current_path admin_campus_space_path(@guarapuava, space)
    within("#space_status") { assert_text "Disponível" }
  end

  test "admin deactivates a space after confirming and reactivates it" do
    space = create(:space, campus: @guarapuava, building: @bloco_b, name: "Sala 1")
    visit admin_campus_space_path(@guarapuava, space)

    accept_confirm(/Desativar o ambiente Sala 1\? Ele deixará de aparecer na reserva/) do
      click_on "Desativar"
    end

    assert_flash_message "Ambiente desativado. Ele deixa de aparecer na reserva."
    within("#space_status") { assert_text "Desativado" }
    assert_button "Reativar"
    assert_no_button "Desativar"
    assert_no_link "Marcar como indisponível"

    visit admin_campus_spaces_path(@guarapuava)
    within("tbody tr", text: "Sala 1") { assert_text "Desativado" }

    visit admin_campus_space_path(@guarapuava, space)
    click_on "Reativar"

    assert_flash_message "Ambiente reativado. Ele volta a aparecer na reserva e pode ser reservado."
    within("#space_status") { assert_text "Disponível" }
    assert_button "Desativar"
  end

  test "keeps the status when the deactivation is not confirmed" do
    space = create(:space, :unavailable, campus: @guarapuava, name: "Sala 1")
    visit admin_campus_space_path(@guarapuava, space)

    dismiss_confirm(/Para impedir as reservas só por um tempo/) do
      click_on "Desativar"
    end

    within("#space_status") { assert_text "Indisponível" }
    assert space.reload.unavailable?
  end

  test "keeps the space when the deletion is not confirmed" do
    space = create(:space, campus: @guarapuava, name: "Sala 1")
    visit admin_campus_space_path(@guarapuava, space)

    dismiss_confirm(/A exclusão não pode ser desfeita/) do
      click_on "Excluir"
    end

    visit admin_campus_spaces_path(@guarapuava)
    assert_selector "tbody tr", text: "Sala 1"
  end

  test "admin fills in the form using only the keyboard" do
    visit new_admin_campus_space_path(@guarapuava)

    assert_equal "space_building_id", page.evaluate_script("document.activeElement.id")
    send_keys "Bloco B", :tab, "Audit", :tab, "Sala 7", :tab, "Térreo", :tab, "Termo", :tab, :tab, :tab, :tab, :space, :tab, :tab, :enter

    assert_flash_message "Ambiente cadastrado com sucesso."
    assert_selector "h1", text: "Sala 7"
    within("#space_category") { assert_text "Auditório" }
    within("#space_requires_accompaniment") { assert_text "Exigido" }
  end

  private

    def building_options
      find_field("Bloco").all("option").map(&:text)
    end
end
