class CreateReservationRequests < ActiveRecord::Migration[8.1]
  # The position of a period in this text puts the periods of the day in order.
  PERIODS = "M1M2M3M4M5M6T1T2T3T4T5T6N1N2N3N4N5"

  def change
    # Lets the exclusion constraint compare ids and dates with "=".
    enable_extension "btree_gist"

    create_table :reservation_requests do |t|
      # No index of its own: the index below starts with space_id.
      t.references :space, null: false, foreign_key: true, index: false
      t.references :requester, null: false, foreign_key: { to_table: :users }
      t.references :usage_term_version, null: false, foreign_key: true
      t.date :date, null: false
      t.string :first_period, null: false
      t.string :last_period, null: false
      t.text :justification, null: false
      t.string :status, null: false, default: "under_review"
      # Empty when the system decided.
      t.references :decided_by, foreign_key: { to_table: :users }
      t.datetime :decided_at
      t.text :denial_reason
      t.text :intervention_justification
      t.boolean :supervision_confirmed, null: false, default: false
      t.boolean :accompaniment_confirmed, null: false, default: false

      t.timestamps

      t.index [ :space_id, :date ]
      t.check_constraint "status IN ('under_review', 'approved', 'denied', 'cancelled', 'completed')",
                         name: "reservation_requests_status_known"
      t.check_constraint "status <> 'denied' OR denial_reason IS NOT NULL", name: "reservation_requests_denial_has_reason"
      t.check_constraint "first_period ~ '^([MT][1-6]|N[1-5])$' AND last_period ~ '^([MT][1-6]|N[1-5])$'",
                         name: "reservation_requests_periods_known"
      t.check_constraint "LEFT(first_period, 1) = LEFT(last_period, 1) AND first_period <= last_period",
                         name: "reservation_requests_periods_in_order_in_one_shift"
      # Two approved reservations never share a period of the same space. A space and its subspaces are
      # different spaces here: that conflict is checked by the application.
      t.exclusion_constraint "space_id WITH =, date WITH =, " \
                             "int4range(STRPOS('#{PERIODS}', first_period), STRPOS('#{PERIODS}', last_period), '[]') WITH &&",
                             using: :gist, where: "status = 'approved'", name: "reservation_requests_no_double_booking"
    end
  end
end
