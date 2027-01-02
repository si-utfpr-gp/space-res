require "test_helper"

class SpaceResponsibilityLinkTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin, name: "Ana")
    @space = create(:space, name: "Laboratório")
    @rita = create(:user, :responsible, name: "Rita Lima")
  end

  test "links many users at once and records each one" do
    assert link(@rita, @author)

    assert_equal [ "Ana", "Rita Lima" ], @space.responsibles.pluck(:name).sort
    assert_equal [ [ "responsible_linked", "Laboratório: Ana", @author.id ], [ "responsible_linked", "Laboratório: Rita Lima", @author.id ] ], audit
  end

  test "who is already linked is neither repeated nor recorded again" do
    link(@rita)

    assert link(@rita, @author)
    assert_equal 2, @space.responsibilities.count
    assert_equal 2, AuditLog.count
  end

  test "links nobody when one of them has no role, and tells who" do
    assert_not link(@rita, create(:user, name: "Davi"))

    assert_equal [ "Davi não tem mais o perfil de responsável. Ninguém foi vinculado." ], @space.errors.full_messages
    assert_empty @space.responsibles.reload
    assert_empty AuditLog.all
  end

  test "asks for at least one user" do
    assert_not link
    assert_equal [ "Selecione ao menos uma pessoa." ], @space.errors.full_messages
  end

  test "does not accept a subspace, a user without the role or the same user twice" do
    subspace = create(:space, parent: @space, campus: @space.campus)
    link(@rita)

    assert SpaceResponsibility.new(space: subspace, user: @rita).invalid?
    assert SpaceResponsibility.new(space: @space, user: create(:user)).invalid?
    assert SpaceResponsibility.new(space: @space, user: @rita).invalid?
    assert SpaceResponsibility.new(space: @space, user: @author).valid?
  end

  test "unlinks and records it" do
    responsibility = create(:space_responsibility, space: @space, user: @rita)

    responsibility.unlink(author: @author)

    assert_empty @space.responsibles.reload
    assert_equal [ [ "responsible_unlinked", "Laboratório: Rita Lima", @author.id ] ], audit
  end

  private

    def link(*users)
      @space.link_responsibles(users.map(&:id), author: @author)
    end

    def audit
      AuditLog.pluck(:action, :auditable_label, :user_id).sort
    end
end
