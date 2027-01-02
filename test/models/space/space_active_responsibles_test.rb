require "test_helper"

class SpaceActiveResponsiblesTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin)
    @space = create(:space)
    @user = create(:user, :responsible)
  end

  test "needs both the role and the link" do
    assert_empty @space.active_responsibles

    responsibility = create(:space_responsibility, space: @space, user: @user)
    assert_equal [ @user ], @space.active_responsibles
    assert responsibility.active?
  end

  test "an administrator linked to the space is an active responsible" do
    create(:space_responsibility, space: @space, user: @author)

    assert_equal [ @author ], @space.active_responsibles
  end

  test "who loses the role stops counting and counts again when it comes back" do
    create(:space_responsibility, space: @space, user: @user)

    @user.update_audited({ role: "user" }, author: @author)
    assert_empty @space.active_responsibles
    assert_equal [ @user ], @space.responsibles

    @user.update_audited({ role: "responsible" }, author: @author)
    assert_equal [ @user ], @space.active_responsibles
  end

  test "a subspace has those of its space, and no other" do
    create(:space_responsibility, space: @space, user: @user)
    create(:space_responsibility)

    assert_equal [ @user ], create(:space, parent: @space, campus: @space.campus).active_responsibles
  end

  test "deleting a space unlinks its responsible users and records it" do
    create(:space_responsibility, space: @space, user: @user)

    assert @space.destroy_with_responsibilities(author: @author)

    assert_empty SpaceResponsibility.all
    assert_equal [ "responsible_unlinked" ], AuditLog.pluck(:action)
  end

  test "a space that cannot be deleted keeps its responsible users" do
    create(:space_responsibility, space: @space, user: @user)
    create(:space, parent: @space, campus: @space.campus)

    Space.transaction(requires_new: true) { assert_not @space.destroy_with_responsibilities(author: @author) }

    assert @space.errors.any?
  end
end
