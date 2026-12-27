# Makes a user responsible for a space and its subspaces.
class SpaceResponsibility < ApplicationRecord
  belongs_to :user
  belongs_to :space

  def audit_label
    "#{space.audit_label}: #{user.name}"
  end
end
