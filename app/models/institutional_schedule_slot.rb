# A class period of a weekday (Date#wday) in which the institution regularly works.
class InstitutionalScheduleSlot < ApplicationRecord
  # From Monday to Sunday, as the schedule is shown.
  WEEKDAYS = [ 1, 2, 3, 4, 5, 6, 0 ].freeze

  # Without a schedule, every period is outside it.
  def self.covers?(date, period)
    exists?(weekday: date.wday, period: period)
  end

  # The only way to write the schedule, whoever it comes from: the page of the administrator or, in the
  # future, an integration, with nil (the system) as the author. Takes every [weekday, period] of the new
  # schedule and replaces the saved one, or refuses all of them when one is unknown.
  def self.replace_all(slots, campus:, author:)
    slots = slots.uniq
    return false unless (slots - WEEKDAYS.product(ClassPeriod::CODES)).empty?

    # The lock makes two saves at the same time wait for each other.
    campus.with_lock do
      saved = pluck(:weekday, :period)
      next true if saved.sort == slots.sort

      delete_all
      insert_all!(slots.map { |weekday, period| { weekday: weekday, period: period } }) if slots.any?
      AuditLog.record!("institutional_schedule_#{saved.empty? ? "registered" : "updated"}", campus, author: author)
      true
    end
  end
end
