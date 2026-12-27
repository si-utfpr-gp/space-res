require "test_helper"

class UserUpdateAuditedTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin)
  end

  test "records each role gained, since roles include the previous ones" do
    user = create(:user)

    assert user.update_audited({ role: "admin" }, author: @author)

    assert_equal %w[ responsible_role_assigned admin_role_assigned ], audited_actions(user)
    assert_equal [ @author ], AuditLog.where(auditable: user).map(&:user).uniq
  end

  test "records each role lost" do
    user = create(:user, :admin)

    assert user.update_audited({ role: "user" }, author: @author)

    assert_equal %w[ admin_role_revoked responsible_role_revoked ], audited_actions(user)
  end

  test "records only the administrator role when the user stays responsible" do
    user = create(:user, :admin)

    assert user.update_audited({ role: "responsible" }, author: @author)

    assert_equal %w[ admin_role_revoked ], audited_actions(user)
  end

  test "records nothing when the role stays the same" do
    user = create(:user, :responsible)

    assert_no_difference("AuditLog.count") { user.update_audited({ role: "responsible" }, author: @author) }
  end

  test "keeps the role when the audit record fails" do
    user = create(:user)
    missing_author = create(:user).tap { |author| User.where(id: author.id).delete_all }

    assert_raises(ActiveRecord::InvalidForeignKey) { user.update_audited({ role: "admin" }, author: missing_author) }

    assert User.find(user.id).user?
  end

  test "keeps the links to spaces when the role is revoked" do
    responsibility = create(:space_responsibility, user: create(:user, :responsible))

    assert responsibility.user.update_audited({ role: "user" }, author: @author)

    assert SpaceResponsibility.exists?(responsibility.id)
  end

  test "refuses to revoke the last administrator" do
    assert_no_difference("AuditLog.count") do
      assert_not @author.update_audited({ role: "responsible" }, author: @author)
    end

    assert @author.errors.of_kind?(:role, :last_admin)
    assert @author.reload.admin?
  end

  private

    def audited_actions(user)
      AuditLog.where(auditable: user).order(:id).pluck(:action)
    end
end
