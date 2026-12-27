class Admin::HomeController < Admin::BaseController
  before_action :open_only_campus

  def index
    @campus_summaries = Admin::CampusSummariesQuery.new.call
  end

  private

    def set_breadcrumbs
      add_breadcrumb t("admin.home.index.breadcrumb")
    end

    # With a single campus there is nothing to choose, so the list of campi is skipped.
    def open_only_campus
      return unless selectable_campi.one?

      flash.keep
      redirect_to admin_campus_path(selectable_campi.first)
    end
end
