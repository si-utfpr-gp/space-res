class AddRoleAndInstitutionalLinkToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :role, :string, null: false, default: "user"
    add_column :users, :institutional_link, :string
    execute "UPDATE users SET role = 'admin' WHERE admin"
    remove_column :users, :admin

    add_check_constraint :users, "role IN ('user', 'responsible', 'admin')", name: "users_role_known"
    add_check_constraint :users, "institutional_link IN ('student', 'faculty', 'staff')", name: "users_institutional_link_known"
  end

  # The responsible role and the institutional link have no place in the old table and are lost.
  def down
    add_column :users, :admin, :boolean, null: false, default: false
    execute "UPDATE users SET admin = TRUE WHERE role = 'admin'"
    remove_check_constraint :users, name: "users_institutional_link_known"
    remove_check_constraint :users, name: "users_role_known"
    remove_column :users, :institutional_link
    remove_column :users, :role
  end
end
