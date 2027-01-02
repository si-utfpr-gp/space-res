require "test_helper"

class ClassPeriodTest < ActiveSupport::TestCase
  test "lists the seventeen class periods of 50 minutes" do
    assert_equal %w[ M1 M2 M3 M4 M5 M6 T1 T2 T3 T4 T5 T6 N1 N2 N3 N4 N5 ], ClassPeriod::CODES

    ClassPeriod::SHIFTS.values.flatten(1).each do |code, time|
      starts_at, ends_at = time.split(" – ").map { |clock| Time.zone.parse(clock) }
      assert_equal 50.minutes, ends_at - starts_at, code
    end
  end

  test "has N3 from 20:30 to 21:20, after the evening break" do
    assert_equal "20:30 – 21:20", ClassPeriod::SHIFTS[:evening].to_h["N3"]
  end
end
