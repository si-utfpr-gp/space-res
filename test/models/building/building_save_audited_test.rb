require "test_helper"

class BuildingSaveAuditedTest < ActiveSupport::TestCase
  setup do
    @author = create(:user, :admin)
  end

  test "records a new building" do
    building = build(:building, name: "Bloco R")

    assert building.save_audited(author: @author)

    log = AuditLog.sole
    assert_equal [ "building_created", building, "Bloco R", @author ], [ log.action, log.auditable, log.auditable_label, log.user ]
  end

  test "records an edited building" do
    building = create(:building, name: "Bloco R")
    building.name = "Bloco S"

    assert building.save_audited(author: @author)

    assert_equal [ [ "building_updated", "Bloco S" ] ], AuditLog.pluck(:action, :auditable_label)
  end

  test "records nothing when nothing changes" do
    building = Building.find(create(:building, name: "Bloco R").id)
    building.name = " Bloco  R "

    assert_no_difference("AuditLog.count") { assert building.save_audited(author: @author) }
  end

  test "records nothing when the building is refused" do
    assert_no_difference([ "Building.count", "AuditLog.count" ]) do
      assert_not build(:building, name: "").save_audited(author: @author)
    end
  end
end
