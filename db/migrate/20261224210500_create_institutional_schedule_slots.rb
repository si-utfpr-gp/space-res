# weekday follows Date#wday: 0 is Sunday and 6 is Saturday.
class CreateInstitutionalScheduleSlots < ActiveRecord::Migration[8.1]
  def change
    create_table :institutional_schedule_slots do |t|
      t.integer :weekday, null: false
      t.string :period, null: false

      t.timestamps

      t.index [ :weekday, :period ], unique: true
      t.check_constraint "weekday BETWEEN 0 AND 6", name: "institutional_schedule_slots_weekday_known"
      t.check_constraint "period ~ '^([MT][1-6]|N[1-5])$'", name: "institutional_schedule_slots_period_known"
    end
  end
end
