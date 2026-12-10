class Campus < ApplicationRecord
  has_many :buildings, dependent: :restrict_with_error
  has_many :spaces, dependent: :restrict_with_error
  # Declared after buildings and spaces: the first of them with records stops the deletion, so the
  # refusal names buildings, spaces and departments in this order.
  has_many :departments, dependent: :restrict_with_error

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, normalized_uniqueness: true

  scope :ordered_by_name, -> { order(:name) }

  # The groups of a department select: campi without departments are left out, and both come in name order.
  scope :having_departments_ordered_by_name, -> {
    eager_load(:departments).where.not(departments: { id: nil }).order(:name, "departments.name")
  }
end
