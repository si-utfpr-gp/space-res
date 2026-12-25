class AuditLog < ApplicationRecord
  # Empty when the system is the author.
  belongs_to :user, optional: true
  belongs_to :auditable, polymorphic: true
end
