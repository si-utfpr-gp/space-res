# What a building takes along when it is deleted.
class Admin::BuildingDeletionPresenter
  def initialize(building)
    @building = building
  end

  def spaces
    @spaces ||= @building.spaces.includes(:subspaces).sort_by(&:name)
  end

  def subspaces_of(space)
    space.subspaces.sort_by(&:name)
  end

  def space_ids
    (spaces + subspaces).map(&:id)
  end

  # "2 ambientes e 3 subambientes", or nil without spaces.
  def summary
    return if spaces.empty?

    [ count(:spaces, spaces), (count(:subspaces, subspaces) if subspaces.any?) ].compact.to_sentence
  end

  private

    def subspaces
      spaces.flat_map(&:subspaces)
    end

    def count(kind, records)
      I18n.t("admin.campi.buildings.deletions.#{kind}", count: records.size)
    end
end
