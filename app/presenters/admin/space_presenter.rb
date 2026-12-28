# The texts that show a space in the administrative area, including the ones shown when a record is missing.
class Admin::SpacePresenter
  def self.category_options
    Space.categories.keys.map { |category| [ I18n.t("admin.campi.spaces.category.#{category}"), category ] }
  end

  def initialize(space)
    @space = space
  end

  def building_name
    @space.main_space.building&.name || I18n.t("admin.campi.spaces.no_building")
  end

  # Spaces registered before the categories have none until they are edited.
  def category_label
    I18n.t("admin.campi.spaces.category.#{@space.main_space.category || "none"}")
  end

  def subspaces_label
    I18n.t("admin.campi.spaces.index.subspaces_count", count: @space.subspaces.size)
  end

  # Estação 2 before Estação 10.
  def ordered_subspaces
    @space.subspaces.sort_by { |subspace| subspace.name.downcase.split(/(\d+)/).map { |part| part.match?(/\A\d+\z/) ? [ 0, part.to_i, "" ] : [ 1, 0, part ] } }
  end

  # What each reservation rule means for this space, by rule.
  def reservation_rules
    { "min_advance_hours" => I18n.t("admin.campi.spaces.reservation_rules.min_advance_hours.description", count: @space.min_advance_hours) }.merge(
      %w[ requires_supervision requires_technical_preparation requires_accompaniment ].index_with do |rule|
        I18n.t("admin.campi.spaces.reservation_rules.#{rule}.#{@space.public_send(rule) ? "on" : "off"}")
      end
    )
  end

  def status_label
    I18n.t("admin.campi.spaces.status.#{@space.status}")
  end
end
