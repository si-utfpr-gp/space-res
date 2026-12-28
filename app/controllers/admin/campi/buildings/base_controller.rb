# Actions on one building, nested under it. Their confirmations open in the modal of the layout.
class Admin::Campi::Buildings::BaseController < Admin::Campi::BaseController
  before_action :set_building
  include OpensInModal

  private

    def set_building
      @building = @campus.buildings.find(params.expect(:building_id))
    end

    def modal_origin_path
      admin_campus_buildings_path(@campus)
    end
end
