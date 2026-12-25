# A reservation is an approved request; there is no other record for it.
class ReservationRequest < ApplicationRecord
  belongs_to :space
  belongs_to :requester, class_name: "User"
  belongs_to :usage_term_version
  # Empty when the system decided.
  belongs_to :decided_by, class_name: "User", optional: true

  enum :status, { under_review: "under_review", approved: "approved", denied: "denied",
                  cancelled: "cancelled", completed: "completed" }
end
