# Departments already registered are not moved to a campus: the system is not in use yet, so local
# databases are recreated and populated again (D1 of #90). On a database with departments, the
# required column stops the migration without changing anything.
class AddCampusToDepartments < ActiveRecord::Migration[8.1]
  def change
    remove_index :departments, :name, unique: true
    add_reference :departments, :campus, null: false, foreign_key: true, index: false
    add_index :departments, [ :campus_id, :name ], unique: true
  end
end
