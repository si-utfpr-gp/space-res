require "test_helper"

# Goes through every route, so that a page added without protection fails here.
class AuthenticationRequiredTest < ActionDispatch::IntegrationTest
  PUBLIC_ACTIONS = %w[
    auth/sessions#new
    auth/sessions#create
  ].freeze

  test "redirects visitors to sign in on every page but the sign in" do
    routes = protected_routes
    assert_operator routes.size, :>, 40

    unprotected = routes.reject do |route|
      public_send(route[:verb], route[:path])
      response.redirect? && response.location == new_session_url
    end

    assert_empty unprotected.map { |route| "#{route[:verb]} #{route[:path]} (#{route[:action]})" }
  end

  private

    def protected_routes
      Rails.application.routes.routes.filter_map do |route|
        controller, action = route.defaults.values_at(:controller, :action)
        next unless own_controller?(controller)
        next if PUBLIC_ACTIONS.include?("#{controller}##{action}")

        { verb: route.verb.downcase.to_sym, path: path_of(route), action: "#{controller}##{action}" }
      end
    end

    # Leaves out the routes that Rails and the gems add, such as the health check.
    def own_controller?(controller)
      controller && Rails.root.join("app/controllers/#{controller}_controller.rb").exist?
    end

    # Any value serves for the parameters: the visitor is stopped before the record is looked up.
    def path_of(route)
      route.path.spec.to_s.delete_suffix("(.:format)").gsub(":step", "space").gsub(/:\w+/, "1")
    end
end
