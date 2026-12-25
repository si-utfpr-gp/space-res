class CreateSpaceResponsibilities < ActiveRecord::Migration[8.1]
  def change
    create_table :space_responsibilities do |t|
      # No index of its own: the unique index below starts with user_id.
      t.references :user, null: false, foreign_key: true, index: false
      t.references :space, null: false, foreign_key: true

      t.timestamps

      t.index [ :user_id, :space_id ], unique: true
    end
  end
end
