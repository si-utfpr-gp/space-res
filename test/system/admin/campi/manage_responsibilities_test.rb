require "application_system_test_case"

class ManageResponsibilitiesTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    create(:user, :responsible, name: "Rita Lima", email_address: "rita.lima.dos.santos.pereira@professores.example.com")
    create(:user, :responsible, name: "Otávio Reis", email_address: "otavio@example.com")
    10.times { |number| create(:user, :responsible, name: "Pessoa #{number}") }
    @space = create(:space, :complete, name: "Laboratório")
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  test "admin searches, links many users at once and unlinks them" do
    link_and_unlink
  end

  # 320 CSS px is the width WCAG 1.4.10 (Reflow) requires to work without horizontal scrolling.
  test "admin does the same on a phone, without horizontal scrolling" do
    page.current_window.resize_to(320, 640)

    link_and_unlink do
      assert_operator page.evaluate_script("document.documentElement.scrollWidth"), :<=, page.evaluate_script("document.documentElement.clientWidth")
    end
  end

  private

    def link_and_unlink
      visit admin_campus_space_path(@space.campus, @space)
      assert_text "Sem responsável ativo."

      click_on "Vincular responsáveis"
      within "dialog" do
        click_on "Vincular"
        assert_text "Selecione ao menos uma pessoa."

        assert_no_selector "li"
        find("summary", text: "Selecione").click
        assert_selector "li[data-name]", count: 10
        assert_text "Mostrando 10 de 13."
        search "otavio r"
        assert_selector "li[data-name]", count: 1
        assert_no_text "Mostrando"
        check "Otávio Reis"
        search "professores.example"
        assert_no_text "otavio@example.com"
        check "Rita Lima"
        search "ninguém"
        assert_text "Nenhuma pessoa encontrada."
        yield if block_given?
        search_field.send_keys(:enter, :escape)
        assert_no_selector "li"
        assert_selector "summary", text: "Otávio Reis, Rita Lima"
        click_on "Vincular"
      end

      assert_flash_message "Responsáveis vinculados com sucesso."
      assert_no_selector "dialog"
      assert_selector "#responsibilities li", count: 2
      assert_no_text "Sem responsável ativo."
      yield if block_given?

      click_on "Vincular responsáveis"
      within "dialog" do
        find("summary", text: "Selecione").click
        search "otavio"
        assert_field "Otávio Reis", checked: true, disabled: true
        assert_text "Já vinculado"
        click_on "Cancelar"
      end

      accept_confirm(/A pessoa deixa de ser responsável/) { unlink("Otávio Reis") }
      assert_selector "#responsibilities li", count: 1
      accept_confirm(/O ambiente fica sem responsável ativo/) { unlink("Rita Lima") }

      assert_flash_message "Responsável desvinculado com sucesso."
      assert_no_selector "#responsibilities li"
    end

    def unlink(name)
      find_button("Desvincular #{name}", enable_aria_label: true).tap { |button| assert_operator button.rect.height, :>=, 44 }.click
    end

    def search_field
      find("input[type='search']")
    end

    def search(text)
      search_field.set(text)
    end
end
