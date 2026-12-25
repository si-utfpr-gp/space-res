require "test_helper"

class AuditLogConstraintsTest < ActiveSupport::TestCase
  test "database requires action, object and label, and accepts a record of the system without author" do
    space = create(:space)

    %i[ action auditable_type auditable_id auditable_label ].each do |column|
      assert_raises(ActiveRecord::NotNullViolation, "expected #{column} to be required") do
        build(:audit_log, auditable: space).tap { |log| log[column] = nil }.save!(validate: false)
      end
    end
    assert create(:audit_log, auditable: space, user: nil).persisted?
  end
end
