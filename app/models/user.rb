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

  scope :ordered_by_name, -> { order(:name) }

  # Responsible users review the requests of their spaces; administrators, those of any space.
  def reviews_requests?
    responsible? || admin?
  end

  def audit_label
    name
  end
end
