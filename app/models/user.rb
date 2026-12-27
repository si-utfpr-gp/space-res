class User < ApplicationRecord
  include Avatarable

  belongs_to :department, optional: true
  has_many :sessions, dependent: :destroy

  # Each role includes the previous ones: an administrator can do all that a responsible user can.
  enum :role, { user: "user", responsible: "responsible", admin: "admin" }, validate: true
  enum :institutional_link, { student: "student", faculty: "faculty", staff: "staff" }

  has_secure_password
  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: { case_sensitive: false }, format: { with: RegexPatterns::EMAIL }
  validates :password, length: { minimum: 6 }, if: :password_digest_changed?
  # optional: true skips the existence check; this one refuses a new id that matches no department.
  validates :department, presence: true, if: -> { department_id_changed? && !department_id.nil? }

  validate :system_keeps_an_admin, on: :update, if: -> { role_changed?(from: "admin") }

  scope :ordered_by_name, -> { order(:name) }

  # Responsible users review the requests of their spaces; administrators, those of any space.
  def reviews_requests?
    responsible? || admin?
  end

  # Saves the change together with the audit record of each role gained or lost. Changes wait for each other
  # on the lock, so that administrators revoked at the same time cannot leave the system without one.
  def update_audited(attributes, author:)
    transaction do
      User.admin.order(:id).lock.load
      lock!
      previous_role = role
      update(attributes).tap { |updated| audit_role_change(previous_role, author) if updated }
    end
  end

  def audit_label
    name
  end

  private

    def system_keeps_an_admin
      errors.add(:role, :last_admin) if User.admin.where.not(id: id).none?
    end

    def audit_role_change(previous_role, author)
      previous_roles, current_roles = included_roles(previous_role), included_roles(role)

      (current_roles - previous_roles).each { |gained| AuditLog.record!("#{gained}_role_assigned", self, author: author) }
      (previous_roles - current_roles).reverse_each { |lost| AuditLog.record!("#{lost}_role_revoked", self, author: author) }
    end

    def included_roles(role)
      self.class.roles.keys[..self.class.roles.keys.index(role)]
    end
end
