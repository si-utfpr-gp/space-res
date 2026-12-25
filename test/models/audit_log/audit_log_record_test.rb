require "test_helper"

class AuditLogRecordTest < ActiveSupport::TestCase
  setup do
    @building = create(:building, name: "Bloco B")
    @author = create(:user, :admin)
  end

  test "records author, action, object, label and time" do
    freeze_time

    log = AuditLog.record!("building_created", @building, author: @author).reload

    assert_equal [ @author, "building_created", @building, "Bloco B", Time.current ],
                 [ log.user, log.action, log.auditable, log.auditable_label, log.created_at ]
    assert_nil log.intervention_justification
  end

  test "records the system as author" do
    assert_nil AuditLog.record!("building_deactivated", @building, author: nil).reload.user
  end

  test "records the justification of an intervention" do
    log = AuditLog.record!("admin_intervention", @building, author: @author, intervention_justification: "Responsável em férias.")

    assert_equal "Responsável em férias.", log.reload.intervention_justification
  end

  test "refuses an unknown action" do
    error = assert_raises(ActiveRecord::RecordInvalid) { AuditLog.record!("building_painted", @building, author: @author) }

    assert error.record.errors.of_kind?(:action, :inclusion)
  end

  test "undoes the action when its record fails" do
    assert_raises(ActiveRecord::RecordInvalid) do
      Building.transaction(requires_new: true) do
        @building.update!(name: "Bloco Z")
        AuditLog.record!("building_painted", @building, author: @author)
      end
    end

    assert_equal "Bloco B", @building.reload.name
  end
end
