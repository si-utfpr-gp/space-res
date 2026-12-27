# The pages inside one campus. The campus comes from the URL, and its registrations are always
# looked up through it, so a building or space of another campus is not found.
class Admin::Campi::BaseController < Admin::BaseController
  before_action :set_campus, :require_campus_access

  private

    def set_campus
      @campus = Campus.find(params.expect(:campus_id))
    end
end
