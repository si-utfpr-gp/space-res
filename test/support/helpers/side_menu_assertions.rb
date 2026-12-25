module SideMenuAssertions
  # Collapsed, the menu keeps the names for screen readers, so its width tells the state.
  def assert_menu_collapsed
    assert_selector "button[aria-expanded='false']", text: "Expandir menu"
    assert_operator menu_width, :<, 80
  end

  def assert_menu_expanded
    assert_selector "button[aria-expanded='true']", text: "Recolher menu"
    assert_operator menu_width, :>, 200
  end

  private

    def menu_width
      find("#users-sidebar").native.size.width
    end
end
