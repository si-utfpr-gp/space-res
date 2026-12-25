require "test_helper"

class UserRoleTest < ActiveSupport::TestCase
  test "new users are regular users" do
    user = create(:user)

    assert_equal "user", user.reload.role
    assert_not user.admin?
  end

  test "rejects an empty role" do
    user = build(:user, role: nil)

    assert_not user.valid?
    assert_includes user.errors[:role], "não está incluído na lista"
  end

  test "admin trait builds an administrator" do
    assert build(:user, :admin).admin?
  end
end
