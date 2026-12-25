# Makes a user responsible for a space and its subspaces.
class SpaceResponsibility < ApplicationRecord
  belongs_to :user
  belongs_to :space
end
