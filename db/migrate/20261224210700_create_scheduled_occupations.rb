# weekday follows Date#wday: 0 is Sunday and 6 is Saturday.
class CreateScheduledOccupations < ActiveRecord::Migration[8.1]
  def change
    create_table :scheduled_occupations do |t|
      t.references :space, null: false, foreign_key: true
      t.date :starts_on, null: false
      t.date :ends_on, null: false
      t.integer :weekday, null: false
      t.string :first_period, null: false
      t.string :last_period, null: false

      t.timestamps

      t.check_constraint "starts_on <= ends_on", name: "scheduled_occupations_dates_in_order"
      t.check_constraint "weekday BETWEEN 0 AND 6", name: "scheduled_occupations_weekday_known"
      t.check_constraint "first_period ~ '^([MT][1-6]|N[1-5])$' AND last_period ~ '^([MT][1-6]|N[1-5])$'",
                         name: "scheduled_occupations_periods_known"
      t.check_constraint "LEFT(first_period, 1) = LEFT(last_period, 1) AND first_period <= last_period",
                         name: "scheduled_occupations_periods_in_order_in_one_shift"
    end

    create_table :scheduled_occupation_occurrences do |t|
      # No index of its own: the unique index below starts with scheduled_occupation_id.
      t.references :scheduled_occupation, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.date :date, null: false

      t.timestamps

      t.index [ :scheduled_occupation_id, :date ], unique: true
    end
  end
end
