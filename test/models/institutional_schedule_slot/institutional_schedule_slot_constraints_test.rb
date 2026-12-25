require "test_helper"
require "support/check_violation_assertion"

class InstitutionalScheduleSlotConstraintsTest < ActiveSupport::TestCase
  include CheckViolationAssertion

  test "database rejects a repeated weekday and period" do
    create(:institutional_schedule_slot, weekday: 1, period: "M1")

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:institutional_schedule_slot, weekday: 1, period: "M1").save!(validate: false)
    end
  end

  test "database rejects an invalid weekday" do
    [ -1, 7 ].each do |weekday|
      assert_check_violation("expected #{weekday} to be refused") { create(:institutional_schedule_slot, weekday: weekday) }
    end
  end

  test "database rejects a period that does not exist" do
    %w[ M0 M7 N6 X1 ].each do |period|
      assert_check_violation("expected #{period} to be refused") { create(:institutional_schedule_slot, period: period) }
    end
  end
end
