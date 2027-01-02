class Space < ApplicationRecord
  include AuditedSave

  belongs_to :campus
  belongs_to :building, optional: true
  belongs_to :department, optional: true
  belongs_to :usage_term, optional: true
  # A space with a parent is a subspace: it uses the building, the usage term and the category of the parent.
  belongs_to :parent, class_name: "Space", optional: true
  has_many :subspaces, class_name: "Space", foreign_key: :parent_id, inverse_of: :parent, dependent: :restrict_with_error
  has_many :responsibilities, class_name: "SpaceResponsibility"
  has_many :responsibles, through: :responsibilities, source: :user

  # A space stays in the campus it was registered in; one in the wrong campus is deleted and registered
  # again. Writing the campus of a saved space raises ActiveRecord::ReadonlyAttributeError, even with
  # the same campus (assign_attributes(campus:), campus.spaces << space).
  attr_readonly :campus_id

  NAME_MAX_LENGTH = 50
  DESCRIPTION_MAX_LENGTH = 255
  UNAVAILABILITY_REASON_MAX_LENGTH = 100
  MAX_ADVANCE_HOURS = 365 * 24
  # What each space and subspace defines about its own reservations (RN13).
  RESERVATION_RULES = %w[ min_advance_hours requires_supervision requires_technical_preparation requires_accompaniment ].freeze

  # A change of status asked from a status it does not start from: a repeated action, or a page opened
  # before another administrator's change.
  class StatusConflict < StandardError; end

  # Unavailable: still listed for reservation, but cannot be reserved. Deactivated: no longer listed.
  enum :status, { available: "available", unavailable: "unavailable", deactivated: "deactivated" }

  enum :category, { classroom: "classroom", laboratory: "laboratory", auditorium: "auditorium",
                    meeting_room: "meeting_room", sports_court: "sports_court" },
                  validate: { allow_nil: true }

  normalizes :name, with: ->(name) { name.squish }
  # Browsers send a line break as two characters, but count it as one in the maxlength of the field.
  normalizes :description, with: ->(description) { description.gsub("\r\n", "\n") }
  normalizes :unavailability_reason, with: ->(reason) { reason.squish.presence }

  validates :name, presence: true, length: { maximum: NAME_MAX_LENGTH }
  validates :description, presence: true, length: { maximum: DESCRIPTION_MAX_LENGTH }
  validates :name, uniqueness: { case_sensitive: false, scope: :building_id }, unless: :without_building?
  validates :name, uniqueness: { case_sensitive: false, scope: :campus_id, conditions: -> { where(building_id: nil, parent_id: nil) },
                                 message: :taken_without_building }, if: -> { without_building? && parent_id.nil? }
  validates :name, uniqueness: { case_sensitive: false, scope: :parent_id, message: :taken_in_parent }, if: :subspace?
  # optional: true skips the existence check; these refuse a new id that matches no record.
  validates :building, presence: true, if: -> { building_id_changed? && !without_building? }
  validates :department, presence: true, if: -> { department_id_changed? && !department_id.nil? }
  validates :usage_term, presence: true, if: -> { usage_term_id_changed? && !usage_term_id.nil? }
  # A blank value from a hand-made request becomes nil, which the column refuses.
  validates :requires_approval, inclusion: { in: [ true, false ] }
  validates :min_advance_hours, numericality: { only_integer: true, in: 0..MAX_ADVANCE_HOURS, message: :invalid_hours }
  validates :requires_supervision, :requires_technical_preparation, :requires_accompaniment, inclusion: { in: [ true, false ] }
  # Asked only when an administrator registers or edits: the spaces registered before these rules still
  # change status without them.
  validate :main_space_is_complete, on: :registration, unless: :subspace?
  validate :building_is_active, on: :registration, if: -> { building && (new_record? || building_id_changed?) }
  validate :parent_can_be_divided, on: :registration, if: -> { subspace? && new_record? }
  validate :building_belongs_to_campus, if: -> { building_id_changed? || campus_id_changed? }
  validate :department_belongs_to_campus, if: -> { department_id_changed? || campus_id_changed? }
  validates :unavailability_reason, presence: true, length: { maximum: UNAVAILABILITY_REASON_MAX_LENGTH }, if: :unavailable?

  # The reason only means something while the space is unavailable.
  before_save :forget_unavailability_reason, unless: :unavailable?

  # The spaces that are not part of another one.
  scope :main, -> { where(parent_id: nil) }

  # Unavailable spaces are active too: only deactivated ones left the reservations for good.
  scope :active, -> { where.not(status: :deactivated) }

  # Spaces that RN06 keeps from being deleted: with a request, in any status, or a scheduled occupation.
  scope :with_history, -> {
    where(id: ReservationRequest.select(:space_id)).or(where(id: ScheduledOccupation.select(:space_id)))
  }

  scope :ordered_by_campus_building_and_name, -> {
    eager_load(:campus, :building)
      .order("campi.name", Arel.sql("buildings.name IS NULL"), "buildings.name", "spaces.name")
  }

  # How many spaces are in each status, leaving out the statuses without spaces.
  def self.counts_by_status
    group(:status).count
  end

  def without_building?
    building_id.nil?
  end

  def subspace?
    !parent_id.nil?
  end

  # The space that holds the building, the usage term and the category.
  def main_space
    parent || self
  end

  # Holds the building or the parent, so that neither is deactivated or deleted while the space is saved.
  def save_audited(author:)
    transaction do
      (parent || building)&.lock!
      super
    end
  end

  # "Estação" and 3 give Estação 1 to Estação 3, or go on from the last number in use. A single
  # subspace that continues no sequence keeps the name as typed.
  def next_subspace_names(name, quantity)
    numbered = /\A#{Regexp.escape(name)} (\d+)\z/i
    numbers = subspaces.pluck(:name).filter_map { |taken| taken[numbered, 1]&.to_i }
    return [ name ] if quantity == 1 && numbers.empty?

    first = numbers.max.to_i + 1
    (first...first + quantity).map { |number| "#{name} #{number}" }
  end

  # Who reviews the requests of the space (RN08): linked to it, or to the space it is part of, and with a
  # role that reviews requests. Without anyone, the administrators review them.
  def active_responsibles
    main_space.responsibles.reviewers
  end

  # Links all the given users, with an audit record for each one, or none of them. Who is already linked
  # stays as it is. The lock makes two administrators linking at the same time wait for each other.
  def link_responsibles(user_ids, author:)
    with_lock do
      errors.clear
      users = User.where(id: user_ids).order(:id).to_a
      errors.add(:base, :no_responsible_chosen) if users.empty?
      users.reject(&:reviews_requests?).each { |user| errors.add(:base, :responsible_without_role, name: user.name) }
      next false if errors.any?

      linked_ids = responsibilities.pluck(:user_id)
      users.reject { |user| user.id.in?(linked_ids) }.each do |user|
        AuditLog.record!("responsible_linked", responsibilities.create!(user: user), author: author)
      end
      true
    end
  end

  # A space with subspaces is not deleted, and keeps its responsible users.
  def destroy_with_responsibilities(author:)
    transaction do
      responsibilities.each { |responsibility| responsibility.unlink(author: author) }
      responsibilities.reset
      destroy || raise(ActiveRecord::Rollback)
    end
  end

  def audit_label
    parent ? "#{parent.name} / #{name}" : name
  end

  def mark_unavailable(reason)
    change_status_from(:available) { update(status: :unavailable, unavailability_reason: reason) }
  end

  def change_unavailability_reason(reason)
    change_status_from(:unavailable) { update(unavailability_reason: reason) }
  end

  def end_unavailability
    change_status_from(:unavailable) { update!(status: :available) }
  end

  def deactivate
    change_status_from(:available, :unavailable) { update!(status: :deactivated) }
  end

  def reactivate
    change_status_from(:deactivated) { update!(status: :available) }
  end

  private

    def main_space_is_complete
      errors.add(:building, :blank) if building_id.nil?
      errors.add(:category, :inclusion) if category.nil?
      errors.add(:usage_term, :blank) if usage_term_id.nil?
    end

    def building_is_active
      errors.add(:building, :inactive) if building.inactive?
    end

    def parent_can_be_divided
      errors.add(:base, :parent_is_subspace) if parent.subspace?
      errors.add(:base, :parent_deactivated) if parent.deactivated?
    end

    def building_belongs_to_campus
      return if building.nil? || campus.nil? || building.campus_id == campus_id

      errors.add(:building, :other_campus)
    end

    def department_belongs_to_campus
      return if department.nil? || campus.nil? || department.campus_id == campus_id

      errors.add(:department, :other_campus)
    end

    def forget_unavailability_reason
      self.unavailability_reason = nil
    end

    # Reloads the space inside a locked transaction, so the check and the change see the same saved status.
    def change_status_from(*statuses)
      with_lock do
        raise StatusConflict, "a #{status} space cannot change this way" unless status.to_sym.in?(statuses)

        yield
      end
    end
end
