# The text of a usage term as it was at a registration or edition, kept to know what a requester accepted.
class UsageTermVersion < ApplicationRecord
  belongs_to :usage_term
end
