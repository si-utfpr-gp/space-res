# Adds subspaces to a space, from its own page. Each subspace is then a space with a page of its own.
class Admin::Campi::Spaces::SubspacesController < Admin::Campi::Spaces::BaseController
  include OpensInModal

  before_action :set_form, only: :new

  def create
    @form = Admin::SubspacesForm.new(parent: @space, **subspaces_params)

    if @form.save(author: Current.user)
      flash[:success] = t(".success", count: @form.subspaces.size)
      # The form is inside the modal frame; the refresh loads the whole page of the space again.
      render turbo_stream: turbo_stream.refresh(request_id: nil)
    else
      render :new, layout: false, status: :unprocessable_content
    end
  end

  private

    # A subspace cannot be divided, so it is not found here.
    def set_space
      @space = @campus.spaces.main.find(params.expect(:space_id))
    end

    def set_form
      @form = Admin::SubspacesForm.new(parent: @space)
    end

    def subspaces_params
      params.expect(subspaces: [ :name, :quantity, :description, *Space::RESERVATION_RULES ]).to_h.symbolize_keys
    end

    def modal_origin_path
      admin_campus_space_path(@campus, @space)
    end
end
