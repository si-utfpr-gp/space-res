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

  test "records the institutional link when it is given for the first time" do
    user = create(:user)

    assert user.update_audited({ institutional_link: "student" }, author: @author)

    assert user.reload.student?
    assert_equal %w[ institutional_link_registered ], audited_actions(user)
    assert_equal [ @author ], AuditLog.where(auditable: user).map(&:user)
  end

  test "records the changes to an institutional link already given, erasing it included" do
    user = create(:user, institutional_link: "student")

    assert user.update_audited({ institutional_link: "faculty" }, author: @author)
    assert user.update_audited({ institutional_link: "" }, author: @author)

    assert_nil user.reload.institutional_link
    assert_equal %w[ institutional_link_updated institutional_link_updated ], audited_actions(user)
  end

  test "records nothing when the institutional link stays the same" do
    [ nil, "staff" ].each do |link|
      user = create(:user, institutional_link: link)

      assert_no_difference("AuditLog.count") { user.update_audited({ institutional_link: link.to_s }, author: @author) }
    end
  end

  test "records the role and the institutional link changed together" do
    user = create(:user)

    assert user.update_audited({ role: "responsible", institutional_link: "faculty" }, author: @author)

    assert_equal %w[ responsible_role_assigned institutional_link_registered ], audited_actions(user)
  end

  test "keeps the institutional link when the audit record fails" do
    user = create(:user)
    missing_author = create(:user).tap { |author| User.where(id: author.id).delete_all }

    assert_raises(ActiveRecord::InvalidForeignKey) do
      user.update_audited({ institutional_link: "student" }, author: missing_author)
    end

    assert_nil User.find(user.id).institutional_link
  end

  private

    def audited_actions(user)
      AuditLog.where(auditable: user).order(:id).pluck(:action)
    end
end
