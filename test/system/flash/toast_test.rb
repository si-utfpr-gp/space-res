require "application_system_test_case"

class ToastTest < ApplicationSystemTestCase
  setup do
    sign_in_as create(:user, :admin)
    @department = create(:department, name: "Biblioteca")
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
  end

  test "shows the message at the top right, below the header, until the person closes it" do
    save_department

    assert_flash_message "Departamento atualizado com sucesso."
    toast = shown_toast
    assert_in_delta viewport_width, toast.rect.x + toast.rect.width, 20
    assert_operator toast.rect.y, :>=, find("header", match: :first).rect.height
    assert_operator toast.rect.y, :<, 120

    within(toast) { find("button[aria-label='Fechar']").click }
    # Less than the time it takes to leave by itself.
    assert_no_selector "div.toastify", wait: 1.5
  end

  test "fits a phone, with a close button large enough to touch" do
    page.current_window.resize_to(320, 640)
    save_department

    toast = shown_toast
    assert_operator toast.rect.x, :>=, 0
    assert_operator toast.rect.x + toast.rect.width, :<=, viewport_width
    button = toast.find("button[aria-label='Fechar']")
    assert_operator [ button.rect.width, button.rect.height ].min, :>=, 44
  end

  private

    def shown_toast
      find("div.toastify.on").tap { sleep 0.5 } # until it finishes sliding in
    end

    def save_department
      visit edit_admin_campus_department_path(@department.campus, @department)
      click_on "Salvar"
    end

    def viewport_width
      page.evaluate_script("document.documentElement.clientWidth")
    end
end
