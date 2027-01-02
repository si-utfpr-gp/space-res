require "application_system_test_case"

class ManageSpacesOnPhoneTest < ApplicationSystemTestCase
  LONG_NAME = "Laboratório de Desenvolvimento de Software Livre 1".freeze
  LONG_TERM = "Termo de uso e responsabilidade dos laboratórios de informática e desenvolvimento".freeze
  MIN_TOUCH_TARGET = 44

  setup do
    sign_in_as create(:user, :admin)
    @campus = create(:campus, name: "Guarapuava")
    @building = create(:building, campus: @campus, name: "Bloco B")
    @usage_term = create(:usage_term, title: LONG_TERM)
    page.current_window.resize_to(320, 640)
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  # 320 CSS px is the width WCAG 1.4.10 (Reflow) requires to work without horizontal scrolling.
  test "fits a long name in the list on a 320px wide screen, with the building, category and subspaces" do
    create(:space, :unavailable, category: :laboratory, campus: @campus, building: @building, name: LONG_NAME)
    visit admin_campus_spaces_path(@campus)

    within("tbody tr", text: LONG_NAME) do
      assert_text "Bloco B"
      assert_text "Laboratório"
      assert_text "Sem subambientes"
      assert_text "Indisponível"
      [ find_link("Ver"), find_link("Editar") ].each do |action|
        assert_operator action.rect.width, :>=, MIN_TOUCH_TARGET
        assert_operator action.rect.height, :>=, MIN_TOUCH_TARGET
      end
    end
    assert_operator page.evaluate_script("document.querySelector('table').getBoundingClientRect().right"),
                    :<=, page.evaluate_script("window.innerWidth")
    assert_no_horizontal_scroll
  end

  test "fits the filters on a 320px wide screen with comfortable fields" do
    create(:space, campus: @campus, name: "Sala 1")
    visit admin_campus_spaces_path(@campus)

    [ find_field("Bloco"), find_field("Situação") ].each do |field|
      assert_operator field.rect.height, :>=, MIN_TOUCH_TARGET
    end
    assert_no_horizontal_scroll
  end

  test "fits the space page on a 320px wide screen" do
    space = create(:space, campus: @campus, building: @building, usage_term: @usage_term, name: LONG_NAME,
                   description: "Reservas pelo endereço https://www.utfpr.edu.br/campus/guarapuava/laboratorios/informatica/reservas")
    visit admin_campus_space_path(@campus, space)

    assert_selector "h1", text: LONG_NAME
    assert_text LONG_TERM
    [ find_link("Editar"), find_button("Desativar"), find_button("Excluir") ].each do |action|
      assert_operator action.rect.height, :>=, MIN_TOUCH_TARGET
    end
    assert_no_horizontal_scroll
  end

  test "shows the whole text of the actions of a space on every phone width" do
    spaces = [ create(:space, campus: @campus), create(:space, :unavailable, campus: @campus), create(:space, :deactivated, campus: @campus) ]

    spaces.each do |space|
      visit admin_campus_space_path(@campus, space)
      [ 320, 360, 390, 430, 461, 540, 639, 640, 768 ].each do |width|
        page.current_window.resize_to(width, 640)
        cut = page.evaluate_script(<<~JS)
          [...document.querySelectorAll("#space_actions .btn")]
            .filter((button) => button.scrollHeight > button.clientHeight || button.scrollWidth > button.clientWidth)
            .map((button) => button.textContent.trim())
        JS
        assert_empty cut, "#{space.status}, #{width}px"
      end
    end
  end

  test "admin marks a space as unavailable on a phone and finds the actions easy to tap" do
    space = create(:space, campus: @campus, building: @building, name: LONG_NAME)
    visit admin_campus_space_path(@campus, space)

    click_on "Marcar como indisponível"
    fill_in "Motivo", with: "Sala interditada pela Defesa Civil até a conclusão da reforma do telhado do Bloco B"
    assert_no_horizontal_scroll
    click_on "Salvar"

    assert_flash_message "Ambiente marcado como indisponível."
    [ find_link("Alterar motivo"), find_button("Tornar disponível"), find_button("Desativar") ].each do |action|
      assert_operator action.rect.height, :>=, MIN_TOUCH_TARGET
    end
    assert_no_horizontal_scroll
  end

  test "admin registers a space on a phone, with a comfortable checkbox" do
    visit admin_campus_spaces_path(@campus)
    click_on "Novo ambiente"
    select "Bloco B", from: "Bloco"
    select "Sala de aula", from: "Categoria"
    fill_in "Nome", with: "Sala 1"
    fill_in "Descrição", with: "Sala de aula com 40 carteiras."
    select LONG_TERM, from: "Termo de uso"
    label = find("label", text: "Depende de preparação ou acompanhamento técnico")
    assert_operator label.rect.height, :>=, MIN_TOUCH_TARGET
    label.click
    assert_no_horizontal_scroll
    click_on "Salvar"

    assert_flash_message "Ambiente cadastrado com sucesso."
    assert_text "Precisa de preparação ou acompanhamento técnico"
    assert_no_horizontal_scroll
  end

  test "admin adds subspaces on a phone" do
    space = create(:space, :complete, campus: @campus, name: LONG_NAME)
    visit admin_campus_space_path(@campus, space)

    click_on "Adicionar subambientes"
    within "dialog" do
      fill_in "Nome", with: "Estação"
      fill_in "Quantidade", with: "3"
      fill_in "Descrição", with: "Mesa com computador."
      assert_operator find_button("Adicionar").rect.height, :>=, MIN_TOUCH_TARGET
    end
    assert page.evaluate_script("(dialog => dialog.scrollWidth <= dialog.clientWidth)(document.querySelector('dialog'))")
    within("dialog") { click_on "Adicionar" }

    assert_flash_message "3 subambientes cadastrados com sucesso."
    assert_selector "#subspaces li", count: 3
    assert_no_horizontal_scroll
  end

  test "admin opens the menu and goes from the spaces to the buildings of the campus" do
    visit admin_campus_spaces_path(@campus)

    click_on "Expandir menu"
    within("nav[aria-label='Menu principal']") do
      assert_selector "a[aria-current='page']", text: "Ambientes"
      click_on "Blocos"
    end

    assert_current_path admin_campus_buildings_path(@campus)
  end

  private

    def assert_no_horizontal_scroll
      assert_operator page.evaluate_script("document.documentElement.scrollWidth"),
                      :<=, page.evaluate_script("window.innerWidth")
    end
end
