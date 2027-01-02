# Makes a user responsible for a space and its subspaces. The link only has effect while the user has a
# role that reviews requests: who loses it keeps the link, which works again if the role comes back (RN08).
class SpaceResponsibility < ApplicationRecord
  belongs_to :user
  belongs_to :space

  validates :user, uniqueness: { scope: :space_id }
  validate :user_reviews_requests, :space_is_main, on: :create

  def audit_label
    "#{space.audit_label}: #{user.name}"
  end

  def active?
    user.reviews_requests?
  end

  # Saves the link together with its audit record.
  def link(author:)
    transaction { save.tap { |saved| AuditLog.record!("responsible_linked", self, author: author) if saved } }
  rescue ActiveRecord::RecordNotUnique
    # Another administrator linked the same user between the validation and the insertion.
    errors.add(:user, :taken)
    false
  end

  def unlink(author:)
    with_lock do
      AuditLog.record!("responsible_unlinked", self, author: author)
      destroy!
    end
  end

  private

    def user_reviews_requests
      errors.add(:user, :without_role) if user && !user.reviews_requests?
    end

    # The subspaces have the responsible users of their space.
    def space_is_main
      errors.add(:space, :subspace) if space&.subspace?
    end
end
