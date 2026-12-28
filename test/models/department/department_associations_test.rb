require "test_helper"

class DepartmentAssociationsTest < ActiveSupport::TestCase
  subject { build(:department) }

  should belong_to(:campus)
  should have_many(:users).dependent(:restrict_with_error)
  should have_many(:spaces).dependent(:restrict_with_error)

  test "refuses to delete a department that has users and explains why" do
    department = create(:department)
    create(:user, department: department)

    assert_not department.destroy
    assert Department.exists?(department.id)
    assert_equal [ "Não é possível excluir o departamento porque ele tem usuários vinculados. Troque ou remova o departamento desses usuários antes." ],
                 department.errors.full_messages
  end

  test "refuses to delete a department that answers for spaces and explains why" do
    department = create(:department)
    create(:space, department: department)

    assert_not department.destroy
    assert Department.exists?(department.id)
    assert_equal [ "Não é possível excluir o departamento porque ele tem ambientes vinculados. Troque ou remova o departamento desses ambientes antes." ],
                 department.errors.full_messages
  end

  test "deletes a department without users" do
    department = create(:department)

    assert department.destroy
    assert_not Department.exists?(department.id)
  end
end
