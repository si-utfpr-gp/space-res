class AddStatusToBuildings < ActiveRecord::Migration[8.1]
  def change
    add_column :buildings, :status, :string, null: false, default: "active"
    add_check_constraint :buildings, "status IN ('active', 'inactive')", name: "buildings_status_known"
  end
end
