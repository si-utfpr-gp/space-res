module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    def allow_only_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
      before_action :redirect_with_authenticated, **options
    end
  end

  private

    def redirect_with_authenticated
      if authenticated?
        flash[:warning] = t("sessions.flash.already_signed_in")
        redirect_to signed_in_root_path
      end
    end

    # Where each role starts: administrators in the admin area, everyone else in the dashboard.
    def signed_in_root_path
      Current.user.admin? ? admin_root_path : users_root_path
    end

    def authenticated?
      resume_session
    end

    def require_authentication
      resume_session || request_authentication
    end

    def resume_session
      Current.session ||= find_session_by_cookie
    end

    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id])
    end

    def request_authentication
      session[:return_to_after_authenticating] = request.url
      # main_app: the file routes of Active Storage also come through here.
      redirect_to main_app.new_session_path
    end

    def after_authentication_url
      session.delete(:return_to_after_authenticating) || root_url
    end

    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end
end
