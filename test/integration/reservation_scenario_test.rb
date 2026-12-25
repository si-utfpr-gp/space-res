require "test_helper"
require "support/reservation_scenario"

class ReservationScenarioTest < ActiveSupport::TestCase
  include ReservationScenario

  test "loads two buildings, a laboratory with three stations and a classroom" do
    assert_equal [ "Bloco B", "Bloco C" ], Building.ordered_by_name.map(&:name)

    laboratory = scenario(:spaces, :laboratory)
    assert_equal [ "Estação 1", "Estação 2", "Estação 3" ], laboratory.subspaces.order(:name).map(&:name)
    assert_equal "laboratory", laboratory.category
    assert_equal "classroom", scenario(:spaces, :classroom).category
  end

  test "loads an administrator, the person responsible for the laboratory, a professor and a student" do
    assert scenario(:users, :admin).admin?
    assert scenario(:users, :responsible).responsible?
    assert_equal [ scenario(:users, :responsible) ], scenario(:spaces, :laboratory).responsibles.to_a
    assert_equal %w[ user faculty ], scenario(:users, :professor).values_at(:role, :institutional_link)
    assert_equal %w[ user student ], scenario(:users, :student).values_at(:role, :institutional_link)
  end

  test "loads the institutional schedule from Monday to Friday, from M1 to N5" do
    periods = InstitutionalScheduleSlot.all.group_by(&:weekday).transform_values { |slots| slots.map(&:period).sort }

    assert_equal (1..5).to_a, periods.keys.sort
    assert_equal [ %w[ M1 M2 M3 M4 M5 M6 N1 N2 N3 N4 N5 T1 T2 T3 T4 T5 T6 ] ], periods.values.uniq
  end

  test "fixes the clock on Monday, March 1st 2027, at 08:00 in São Paulo" do
    assert_equal Time.zone.local(2027, 3, 1, 8), Time.current
    assert Time.current.monday?
  end
end
