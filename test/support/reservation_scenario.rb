# The common scenario of the reservation rules, from test/fixtures, with the clock fixed.
#
# Rails writes declared fixtures before the transaction of the test and leaves them in the database,
# where they would reach the tests that count records. Here they are written inside that transaction
# and rolled back with it, so only the tests that include this module see them.
module ReservationScenario
  extend ActiveSupport::Concern

  FIXTURES_PATH = Rails.root.join("test/fixtures")

  included do
    setup :load_reservation_scenario
  end

  # The record of a fixture: scenario(:spaces, :laboratory).
  def scenario(table, label)
    @scenario.fetch(table.to_s).fixtures.fetch(label.to_s).find
  end

  private

    def load_reservation_scenario
      travel_to Time.zone.local(2027, 3, 1, 8)

      names = FIXTURES_PATH.glob("**/*.yml").map { |file| file.relative_path_from(FIXTURES_PATH).to_s.delete_suffix(".yml") }
      ActiveRecord::FixtureSet.reset_cache
      @scenario = ActiveRecord::FixtureSet.create_fixtures(FIXTURES_PATH, names).index_by(&:name)
    end
end
