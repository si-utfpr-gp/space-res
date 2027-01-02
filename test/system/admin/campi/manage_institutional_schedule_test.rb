require "application_system_test_case"

class ManageInstitutionalScheduleTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    @campus = create(:campus, name: "Guarapuava")
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  test "admin marks a period and a whole shift and stays on the page" do
    visit admin_campus_path(@campus)
    click_on "Horário institucional"
    assert_text "Nenhum período marcado"

    slot("Terça, M2, 08:20 – 09:10").click
    assert_no_text "Nenhum período marcado"
    click_on "Marcar a manhã de segunda"
    assert_button "Limpar a manhã de segunda"
    click_on "Salvar"

    assert_flash_message "Horário institucional salvo com sucesso."
    assert slot("Terça, M2, 08:20 – 09:10").checked?
    assert slot("Segunda, M6, 12:00 – 12:50").checked?
    assert_not slot("Segunda, T1, 13:00 – 13:50").checked?

    slot("Segunda, M1, 07:30 – 08:20").click
    assert_button "Marcar a manhã de segunda"
  end

  # 320 CSS px is the width WCAG 1.4.10 (Reflow) requires to work without horizontal scrolling.
  test "admin chooses the days and periods by touch on a phone" do
    page.current_window.resize_to(320, 640)
    visit admin_campus_institutional_schedule_path(@campus)
    assert_fits

    click_on "Marcar a manhã de segunda"
    assert_day "Segunda", marked: 6
    open_day "Domingo"
    assert_no_button "Limpar a manhã de segunda"
    period("N5").click
    assert_day "Domingo", marked: 1
    open_day "Segunda"
    period("M1").click
    assert_day "Segunda", marked: 5
    open_day "Domingo"
    click_on "Salvar"

    assert_flash_message "Horário institucional salvo com sucesso."
    assert_selector "button[aria-pressed='true']", text: "Dom"
    assert_day "Segunda", marked: 5
    assert slot("Domingo, N5, 22:10 – 23:00").checked?
    assert_equal 6, InstitutionalScheduleSlot.count
  end

  test "repeats a day from Monday to Friday, leaving the weekend as it is" do
    create(:institutional_schedule_slot, weekday: 2, period: "N1")
    create(:institutional_schedule_slot, weekday: 0, period: "N1")
    page.current_window.resize_to(375, 720)
    visit admin_campus_institutional_schedule_path(@campus)

    open_day "Sábado"
    period("M1").click
    period("M3").click
    click_on "Repetir de segunda a sexta"
    assert_text "Copiado. Falta salvar."
    click_on "Salvar"

    assert_flash_message "Horário institucional salvo com sucesso."
    assert_no_text "Copiado. Falta salvar."
    assert_equal({ 0 => %w[ N1 ], **(1..6).index_with { %w[ M1 M3 ] } },
                 InstitutionalScheduleSlot.order(:weekday, :period).pluck(:weekday, :period).group_by(&:first).transform_values { |slots| slots.map(&:last) })
  end

  test "keeps the save button in sight on a phone" do
    page.current_window.resize_to(375, 720)
    visit admin_campus_institutional_schedule_path(@campus)

    save = find_button("Salvar").rect
    assert_operator save.y + save.height, :<=, page.evaluate_script("window.innerHeight")
    assert_operator save.height, :>=, 44
  end

  test "fits a tablet, with one day beside the open menu and the seven days with the menu collapsed" do
    page.current_window.resize_to(768, 1024)
    visit admin_campus_institutional_schedule_path(@campus)
    assert_button "Repetir de segunda a sexta"
    assert_fits

    click_on "Recolher menu"
    assert_no_button "Repetir de segunda a sexta"
    assert slot("Domingo, M1, 07:30 – 08:20").visible?
    assert_fits
  end

  private

    # Only the seven-day table has the checkbox itself in sight.
    def slot(label)
      find("input[type='checkbox'][aria-label='#{label}']", visible: :all)
    end

    # The block of a period in the open day.
    def period(code)
      find("td label", text: /\A#{code}\b/)
    end

    def open_day(name)
      find("[role='group'] button", text: name.first(3)).click
    end

    def assert_day(name, marked:)
      assert_selector "[role='group'] button", text: "#{marked}/17", visible: true
      assert_includes find("[role='group'] button", text: name.first(3)).text, "#{marked}/17"
    end

    def assert_fits
      assert_operator page.evaluate_script("document.documentElement.scrollWidth"), :<=, page.evaluate_script("window.innerWidth")
      assert page.evaluate_script(<<~JS), "something is cut or wider than its space"
        [...document.querySelectorAll("main table, main label, main button")].every((element) => element.scrollWidth <= element.clientWidth + 1)
      JS
    end
end
