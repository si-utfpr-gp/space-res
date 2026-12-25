# Records are only inserted, so they have no updated_at. The label stays readable after the audited
# record is deleted, and so there is no foreign key to it.
class CreateAuditLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_logs do |t|
      # Empty when the system is the author.
      t.references :user, foreign_key: true
      t.string :action, null: false
      t.references :auditable, polymorphic: true, null: false
      t.string :auditable_label, null: false
      t.text :intervention_justification
      t.datetime :created_at, null: false, index: true
    end
  end
end
