class Users::BaseController < ActionController::Base
  include Authentication
  include Breadcrumbs

  layout "users/application"
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern

  add_flash_types :success, :warning

  helper_method :can_access_admin_area?, :current_campus, :menu_collapsed?

  private

    def can_access_admin_area?
      admin_policy.access_area?
    end

    # The campus the menu manages: the one of the page or, outside its pages, the only one there is.
    # Without either, the menu offers the choice of campus instead of its sections.
    def current_campus
      campus = @campus if @campus&.persisted?
      campus ||= selectable_campi.first if selectable_campi.one?
      campus if campus && admin_policy.manage_campus?(campus)
    end

    def selectable_campi
      @selectable_campi ||= Campus.ordered_by_name.to_a
    end

    # Written by the side menu itself, so that the page already comes with the menu as it was left.
    def menu_collapsed?
      cookies[:menu_collapsed] == "true"
    end

    # One policy per request, shared by the access checks and the menu.
    def admin_policy
      @admin_policy ||= AdminPolicy.new(Current.user)
    end

    # Always the application layout, even in the pages of a campus: access to it was not granted.
    def deny_access
      clear_breadcrumbs
      render "shared/forbidden", status: :forbidden, layout: "users/application"
    end

    def default_breadcrumbs
      add_breadcrumb t("users.home.dashboard.breadcrumb"), users_root_path
    end
end
