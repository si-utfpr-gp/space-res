require "test_helper"
require "support/check_violation_assertion"

class ScheduledOccupationConstraintsTest < ActiveSupport::TestCase
  include CheckViolationAssertion

  test "database rejects an end before the start" do
    assert_check_violation do
      create(:scheduled_occupation, starts_on: Date.new(2027, 3, 2), ends_on: Date.new(2027, 3, 1))
    end
  end

  test "database rejects invalid periods" do
    [ %w[ M6 T1 ], %w[ M3 M1 ], %w[ M1 M7 ] ].each do |first_period, last_period|
      assert_check_violation("expected #{first_period} to #{last_period} to be refused") do
        create(:scheduled_occupation, first_period: first_period, last_period: last_period)
      end
    end
  end

  test "database rejects a repeated date in the same occupation" do
    occurrence = create(:scheduled_occupation_occurrence)

    assert_raises(ActiveRecord::RecordNotUnique) do
      build(:scheduled_occupation_occurrence, scheduled_occupation: occurrence.scheduled_occupation).save!(validate: false)
    end
  end

  test "deleting an occupation deletes its occurrences" do
    occurrence = create(:scheduled_occupation_occurrence)

    occurrence.scheduled_occupation.delete

    assert_not ScheduledOccupationOccurrence.exists?(occurrence.id)
  end
end
