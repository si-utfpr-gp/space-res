require "test_helper"

class SpaceResponsibilityLinkTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin)
    @space = create(:space, name: "Laboratório")
    @rita = create(:user, :responsible, name: "Rita Lima")
  end

  test "links many users to a space and records each one" do
    [ @rita, @author ].each { |user| assert link(user) }

    assert_equal [ @rita, @author ].sort_by(&:id), @space.responsibles.sort_by(&:id)
    assert_equal [ [ "responsible_linked", "Laboratório: #{@author.name}", @author.id ], [ "responsible_linked", "Laboratório: Rita Lima", @author.id ] ].sort, audit
  end

  test "refuses the same user twice, a user without the role, a subspace and nobody" do
    link(@rita)

    assert_refused :taken, user: @rita
    assert_refused :without_role, user: create(:user)
    assert_refused :required, user: nil
    assert_refused :subspace, attribute: :space, user: @rita, space: create(:space, parent: @space, campus: @space.campus)
  end

  test "refuses a user linked by another administrator at the same time" do
    link(@rita)
    late = SpaceResponsibility.new(space: @space, user: @rita)
    late.define_singleton_method(:save) { super(validate: false) }

    # The failed insertion needs a transaction of its own inside the one of the test.
    assert_not SpaceResponsibility.transaction(requires_new: true) { late.link(author: @author) || raise(ActiveRecord::Rollback) }
    assert late.errors.added?(:user, :taken)
    assert_equal 1, AuditLog.count
  end

  test "unlinks and records it" do
    responsibility = create(:space_responsibility, space: @space, user: @rita)

    responsibility.unlink(author: @author)

    assert_empty @space.responsibles.reload
    assert_equal [ [ "responsible_unlinked", "Laboratório: Rita Lima", @author.id ] ], audit
  end

  private

    def link(user, space: @space)
      SpaceResponsibility.new(space: space, user: user).link(author: @author)
    end

    def assert_refused(error, user:, attribute: :user, space: @space)
      responsibility = SpaceResponsibility.new(space: space, user: user)

      assert_no_difference([ "SpaceResponsibility.count", "AuditLog.count" ]) { assert_not responsibility.link(author: @author) }
      assert_includes responsibility.errors.details[attribute].pluck(:error), error == :required ? :blank : error
    end

    def audit
      AuditLog.pluck(:action, :auditable_label, :user_id).sort
    end
end
