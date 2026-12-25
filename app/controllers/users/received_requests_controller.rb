# The list itself comes with the reservation requests; until then the page only says so.
class Users::ReceivedRequestsController < Users::BaseController
  before_action :require_request_review

  def index
  end

  private

    def require_request_review
      deny_access unless Current.user.reviews_requests?
    end

    def set_breadcrumbs
      add_breadcrumb t("users.received_requests.index.breadcrumb") if Current.user.reviews_requests?
    end
end
