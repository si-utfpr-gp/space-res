require "test_helper"

class AuditLogLabelTest < ActiveSupport::TestCase
  test "keeps the label after the object is deleted" do
    space = create(:space, name: "Sala B101")
    log = AuditLog.record!("space_deleted", space, author: create(:user, :admin))

    space.destroy!

    assert_equal "Sala B101", log.reload.auditable_label
    assert_nil log.auditable
  end

  test "labels a subspace with the name of its parent" do
    laboratory = create(:space, :with_building, name: "Laboratório C3")
    station = create(:space, :subspace, parent: laboratory, name: "Estação 1")

    log = AuditLog.record!("space_created", station, author: create(:user, :admin))

    assert_equal "Laboratório C3 / Estação 1", log.auditable_label
  end
end
