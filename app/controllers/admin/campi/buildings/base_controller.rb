# Actions on one building, nested under it. Their confirmations open in the modal of the layout.
class Admin::Campi::Buildings::BaseController < Admin::Campi::BaseController
  before_action :set_building
  before_action :require_modal, only: :new

  def new
    render layout: false
  end

  private

    def set_building
      @building = @campus.buildings.find(params.expect(:building_id))
    end

    # A confirmation is only a piece of the list, so its address alone leads to the list.
    def require_modal
      redirect_to admin_campus_buildings_path(@campus) unless turbo_frame_request?
    end
end
