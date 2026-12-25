# Versions never change, so they have no updated_at.
class CreateUsageTermVersions < ActiveRecord::Migration[8.1]
  def change
    create_table :usage_term_versions do |t|
      t.references :usage_term, null: false, foreign_key: true
      t.string :title, null: false
      t.text :content, null: false
      t.datetime :created_at, null: false
    end
  end
end
