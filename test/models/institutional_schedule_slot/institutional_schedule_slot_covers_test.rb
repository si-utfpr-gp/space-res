require "test_helper"

class InstitutionalScheduleSlotCoversTest < ActiveSupport::TestCase
  MONDAY = Date.new(2027, 3, 1)

  test "tells whether the period of a date is in the institutional schedule" do
    create(:institutional_schedule_slot, weekday: 1, period: "M1")

    assert InstitutionalScheduleSlot.covers?(MONDAY, "M1")
    assert InstitutionalScheduleSlot.covers?(MONDAY + 7, "M1")
    assert_not InstitutionalScheduleSlot.covers?(MONDAY, "M2")
    assert_not InstitutionalScheduleSlot.covers?(MONDAY + 1, "M1")
  end

  test "includes Sunday" do
    create(:institutional_schedule_slot, weekday: 0, period: "T1")

    assert InstitutionalScheduleSlot.covers?(MONDAY - 1, "T1")
  end

  test "covers nothing without a schedule" do
    assert_not InstitutionalScheduleSlot.covers?(MONDAY, "M1")
  end
end
