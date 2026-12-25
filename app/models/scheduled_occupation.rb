# Class periods of a weekday (Date#wday) that the academic schedule takes from a space during a term.
class ScheduledOccupation < ApplicationRecord
  belongs_to :space
  has_many :occurrences, class_name: "ScheduledOccupationOccurrence", dependent: :delete_all
end
