# A space with a parent is a subspace. The columns the current screens still use (approval,
# unavailability) leave with the issues that rebuild those screens, and so does the requirement of
# category, building and usage term.
class AddSubspacesAndReservationParametersToSpaces < ActiveRecord::Migration[8.1]
  NAME_WITHOUT_BUILDING_INDEX = "index_spaces_on_campus_id_and_lower_name_without_building"

  def change
    # No index of its own: the unique index below starts with parent_id.
    add_reference :spaces, :parent, foreign_key: { to_table: :spaces }, index: false
    add_column :spaces, :category, :string
    add_column :spaces, :min_advance_hours, :integer, null: false, default: 0
    add_column :spaces, :requires_supervision, :boolean, null: false, default: false
    add_column :spaces, :requires_accompaniment, :boolean, null: false, default: false
    add_column :spaces, :requires_technical_preparation, :boolean, null: false, default: false

    add_check_constraint :spaces, "category IN ('classroom', 'laboratory', 'auditorium', 'meeting_room', 'sports_court')",
                         name: "spaces_category_known"
    add_check_constraint :spaces, "min_advance_hours >= 0", name: "spaces_min_advance_hours_not_negative"
    add_check_constraint :spaces, "parent_id IS NULL OR (building_id IS NULL AND usage_term_id IS NULL AND category IS NULL)",
                         name: "spaces_subspace_uses_data_of_parent"
    add_check_constraint :spaces, "parent_id <> id", name: "spaces_parent_is_another_space"

    remove_index :spaces, "campus_id, LOWER(name)", unique: true, where: "building_id IS NULL",
                 name: NAME_WITHOUT_BUILDING_INDEX
    add_index :spaces, "campus_id, LOWER(name)", unique: true, where: "building_id IS NULL AND parent_id IS NULL",
              name: NAME_WITHOUT_BUILDING_INDEX
    add_index :spaces, "parent_id, LOWER(name)", unique: true, name: "index_spaces_on_parent_id_and_lower_name"
  end
end
