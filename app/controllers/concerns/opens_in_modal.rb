# A new page that is only a piece of another one and opens in the modal of the layout. Its address
# alone leads to modal_origin_path, the page it belongs to.
module OpensInModal
  extend ActiveSupport::Concern

  included do
    before_action :require_modal, only: :new
  end

  def new
    render layout: false
  end

  private

    def require_modal
      redirect_to modal_origin_path unless turbo_frame_request?
    end
end
