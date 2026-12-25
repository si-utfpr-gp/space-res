require "test_helper"

class AuditLogImmutabilityTest < ActiveSupport::TestCase
  setup do
    @log = create(:audit_log)
  end

  test "refuses changes" do
    assert_raises(ActiveRecord::ReadOnlyRecord) { @log.update(action: "space_deleted") }
    assert_raises(ActiveRecord::ActiveRecordError) { @log.update_columns(action: "space_deleted") }

    assert_equal "space_created", AuditLog.find(@log.id).action
  end

  test "refuses deletion" do
    assert_raises(ActiveRecord::ReadOnlyRecord) { @log.destroy }
    assert_raises(ActiveRecord::ReadOnlyRecord) { @log.delete }

    assert AuditLog.exists?(@log.id)
  end
end
