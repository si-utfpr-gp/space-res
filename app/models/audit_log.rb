# The history of the relevant actions (RNF03, Quadro A.1 of the TCC specification). Records are only
# inserted: a saved one can be neither changed nor deleted.
class AuditLog < ApplicationRecord
  ACTIONS = %w[
    request_registered request_cancelled request_approved request_denied
    supervision_confirmed accompaniment_confirmed decision_reviewed admin_intervention
    request_denied_by_conflict request_denied_by_deadline request_denied_by_deactivation request_denied_by_occupation
    reservation_completed
    occupation_registered occupation_removed occupation_removed_by_deactivation
    building_created building_updated building_deactivated building_reactivated building_deleted
    space_created space_updated space_deactivated space_reactivated space_deleted
    responsible_linked responsible_unlinked
    institutional_schedule_registered institutional_schedule_updated
    responsible_role_assigned responsible_role_revoked admin_role_assigned admin_role_revoked
    institutional_link_registered institutional_link_updated
    usage_term_updated
    audit_logs_consulted
  ].freeze

  # Empty when the system is the author.
  belongs_to :user, optional: true
  belongs_to :auditable, polymorphic: true

  validates :action, inclusion: { in: ACTIONS }

  # Call it in the transaction of the action, so that neither is saved without the other. The author is
  # always given: nil is the system, even when it acts because of what a user did.
  def self.record!(action, auditable, author:, intervention_justification: nil)
    create!(action: action, auditable: auditable, auditable_label: auditable.audit_label, user: author,
            intervention_justification: intervention_justification)
  end

  def readonly?
    persisted? || super
  end

  # Rails deletes a readonly record without complaint; only destroy checks it.
  def delete
    raise ActiveRecord::ReadOnlyRecord, "audit records cannot be deleted"
  end
end
