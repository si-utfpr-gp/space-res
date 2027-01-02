# Links and unlinks the users responsible for a space, from its own page.
class Admin::Campi::Spaces::ResponsibilitiesController < Admin::Campi::Spaces::BaseController
  include OpensInModal

  before_action :set_users, only: [ :new, :create ]

  def new
    @responsibility = SpaceResponsibility.new
    super
  end

  def create
    @responsibility = SpaceResponsibility.new(space: @space, **params.expect(responsibility: [ :user_id ]))

    if @responsibility.link(author: Current.user)
      flash[:success] = t(".success")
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

    # Lazy relation: only queried when the form is rendered.
    def set_users
      @users = User.reviewers.where.not(id: @space.responsibilities.select(:user_id)).ordered_by_name
    end

    def modal_origin_path
      admin_campus_space_path(@campus, @space)
    end
end
