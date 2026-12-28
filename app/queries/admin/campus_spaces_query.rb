# The spaces of the campus of the filters, without the subspaces, for its listing, in building and name order, narrowed by
# the filters. The campus comes only from the filters, the same one they checked the building
# against. Building and status are filtered in SQL; the name is compared in Ruby with
# ComparableName, so case and accents are ignored. Preloads the campus, the
# building and the subspaces, which the listing shows and counts.
class Admin::CampusSpacesQuery
  def initialize(filters:)
    @filters = filters
  end

  def call
    spaces = @filters.campus.spaces.main.ordered_by_campus_building_and_name.preload(:subspaces)
    spaces = spaces.where(building_id: building_id) if @filters.building
    spaces = spaces.where(category: @filters.category) if @filters.category
    spaces = spaces.where(status: @filters.status) if @filters.status
    return spaces.to_a unless @filters.name

    name = ComparableName.from(@filters.name)
    spaces.select { |space| ComparableName.from(space.name).include?(name) }
  end

  private

    def building_id
      @filters.without_building? ? nil : @filters.building
    end
end
