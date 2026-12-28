# frozen_string_literal: true

# Registers many equal subspaces of a space at once; each one is edited on its own afterwards.
class Admin::SubspacesForm < BaseForm
  include ActiveModel::Attributes

  MAX_QUANTITY = 50

  attribute :name, :string
  attribute :quantity, :integer, default: 1
  attribute :description, :string
  attribute :min_advance_hours
  attribute :requires_supervision, :boolean
  attribute :requires_technical_preparation, :boolean
  attribute :requires_accompaniment, :boolean

  attr_reader :parent, :subspaces

  validates :name, presence: true
  validates :quantity, inclusion: { in: 1..MAX_QUANTITY }

  # The reservation rules start as those of the space.
  def initialize(parent:, **attributes)
    @parent = parent
    @subspaces = []
    super(parent.slice(*Space::RESERVATION_RULES).merge(attributes))
  end

  # All of them or none.
  def save(author:)
    return false if invalid?

    parent.transaction(requires_new: true) do
      parent.lock!
      @subspaces = parent.next_subspace_names(name.squish, quantity).map { |subspace_name| build(subspace_name) }
      refused = @subspaces.find { |subspace| !subspace.save_audited(author: author) }
      next unless refused

      refused.errors.each { |error| errors.add(error.attribute, error.message) }
      raise ActiveRecord::Rollback
    end
    errors.empty?
  end

  private

    def build(subspace_name)
      Space.new(attributes.except("name", "quantity").merge(name: subspace_name, parent: parent, campus: parent.campus))
    end
end
