# Links and unlinks the users responsible for a space, from its own page.
class Admin::Campi::Spaces::ResponsibilitiesController < Admin::Campi::Spaces::BaseController
  include OpensInModal

  before_action :set_users, only: [ :new, :create ]
  before_action :set_chosen_ids, only: [ :new, :create ]

  def create
    if @space.link_responsibles(@chosen_ids, author: Current.user)
      flash[:success] = t(".success", count: @chosen_ids.size)
      # The form is inside the modal frame; the refresh loads the whole page of the space again.
      render turbo_stream: turbo_stream.refresh(request_id: nil)
    else
      render :new, layout: false, status: :unprocessable_content
    end
  end

  # Another administrator may have unlinked the user meanwhile: what was asked is already done.
  def destroy
    @space.responsibilities.find_by(id: params.expect(:id))&.unlink(author: Current.user)
    redirect_to admin_campus_space_path(@campus, @space), success: t(".success"), status: :see_other
  end

  private

    # A subspace has the responsible users of its space, so it is not found here.
    def set_space
      @space = @campus.spaces.main.find(params.expect(:space_id))
    end

    # Who can be linked and who already is, even without the role. Lazy relation: only queried when the
    # form is rendered.
    def set_users
      @users = User.reviewers.or(User.where(id: @space.responsibilities.select(:user_id))).ordered_by_name
    end

    # Without anyone checked, the form sends only a blank.
    def set_chosen_ids
      @chosen_ids = action_name == "create" ? params.expect(responsibility: { user_ids: [] })[:user_ids].compact_blank.map(&:to_i) : []
    end

    def modal_origin_path
      admin_campus_space_path(@campus, @space)
    end
end
