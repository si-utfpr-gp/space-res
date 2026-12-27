class Admin::BaseController < Users::BaseController
  before_action :require_admin_area_access

  private

    def require_admin_area_access
      deny_access unless can_access_admin_area?
    end

    # Runs after @campus is loaded, so an administrator gets not found for a missing campus. Not a
    # view helper: only the controllers of a campus check it.
    def require_campus_access
      deny_access unless admin_policy.manage_campus?(@campus)
    end
end
