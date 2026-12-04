require "test_helper"

class Admin::UserPresenterTest < ActiveSupport::TestCase
  test "shows the department with its campus" do
    department = build(:department, campus: build(:campus, name: "Pato Branco"), name: "Biblioteca")

    assert_equal "Biblioteca (Pato Branco)", Admin::UserPresenter.new(build(:user, department:)).department_name
  end

  test "shows a placeholder for a user without department" do
    assert_equal "Sem departamento", Admin::UserPresenter.new(build(:user, department: nil)).department_name
  end
end
