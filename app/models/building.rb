class Building < ApplicationRecord
  belongs_to :campus
  has_many :spaces, dependent: :restrict_with_error

  # A building stays in the campus it was registered in; one in the wrong campus is deleted and
  # registered again. Writing the campus of a saved building raises ActiveRecord::ReadonlyAttributeError,
  # even with the same campus (assign_attributes(campus:), campus.buildings << building).
  attr_readonly :campus_id

  enum :status, { active: "active", inactive: "inactive" }

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, normalized_uniqueness: { scope: :campus_id }

  scope :ordered_by_name, -> { order(:name) }

  # The buildings, among the given ones, that cannot be deleted: a space or subspace has history (RN06).
  def self.ids_with_history(buildings)
    Space.with_history.left_joins(:parent)
         .where("COALESCE(parents_spaces.building_id, spaces.building_id) IN (?)", buildings.map(&:id))
         .distinct.pluck(Arel.sql("COALESCE(parents_spaces.building_id, spaces.building_id)"))
  end

  def audit_label
    name
  end

  def history?
    self.class.ids_with_history([ self ]).any?
  end

  # Subspaces have no building of their own: they follow their parent.
  def spaces_and_subspaces
    Space.where(building_id: id).or(Space.where(parent_id: Space.where(building_id: id).select(:id)))
  end

  # Each change below is saved together with its audit records. Asking for the status the building
  # already has succeeds and records nothing.

  def save_audited(author:)
    action = new_record? ? "building_created" : "building_updated"

    transaction do
      save.tap { |saved| AuditLog.record!(action, self, author: author) if saved && saved_changes? }
    end
  end

  def deactivate(author:)
    with_lock do
      next true if inactive?
      next refuse(:deactivation_active_spaces) if spaces.active.exists?

      change_status(:inactive, "building_deactivated", author)
    end
  end

  def reactivate(author:)
    with_lock { active? || change_status(:active, "building_reactivated", author) }
  end

  # Deletes the building with its spaces and subspaces, active or not, as long as none has history (RN06).
  # The administrator confirms a list of spaces, so the deletion is refused when they are no longer the same.
  # The locks hold back new requests and status changes until the end.
  def delete_audited(expected_space_ids:, author:)
    with_lock do
      doomed = spaces_and_subspaces.order(:id).lock.to_a
      next refuse(:deletion_history) if history?
      next refuse(:deletion_spaces_changed) if doomed.map(&:id) != expected_space_ids.sort

      delete_with(doomed, author)
    end
  end

  private

    def refuse(reason)
      errors.clear
      errors.add(:base, reason)
      false
    end

    def change_status(status, action, author)
      update!(status: status)
      AuditLog.record!(action, self, author: author)
      true
    end

    def delete_with(doomed, author)
      responsibilities = SpaceResponsibility.where(space: doomed).includes(:user, space: :parent).to_a
      responsibilities.each { |responsibility| AuditLog.record!("responsible_unlinked", responsibility, author: author) }
      doomed.each { |space| AuditLog.record!("space_deleted", space, author: author) }
      AuditLog.record!("building_deleted", self, author: author)

      responsibilities.each(&:destroy!)
      doomed.partition(&:parent_id).each { |spaces| spaces.each(&:destroy!) }
      spaces.reset
      destroy!
      true
    end
end
