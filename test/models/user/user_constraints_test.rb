require "test_helper"
require "support/check_violation_assertion"

class UserConstraintsTest < ActiveSupport::TestCase
  include CheckViolationAssertion

  test "database rejects a department that does not exist" do
    user = create(:user)

    assert_raises(ActiveRecord::InvalidForeignKey) do
      user.update_column(:department_id, 0)
    end
  end

  test "database rejects deleting a department that has users" do
    department = create(:department)
    create(:user, department: department)

    assert_raises(ActiveRecord::InvalidForeignKey) do
      department.delete
    end
  end

  test "database rejects an unknown role" do
    user = create(:user)

    assert_check_violation { User.where(id: user.id).update_all("role = 'guest'") }
  end

  test "database rejects an unknown institutional link" do
    user = create(:user)

    assert_check_violation { User.where(id: user.id).update_all("institutional_link = 'visitor'") }
  end

  test "database accepts a user without an institutional link" do
    assert_nil create(:user, institutional_link: nil).reload.institutional_link
  end
end
