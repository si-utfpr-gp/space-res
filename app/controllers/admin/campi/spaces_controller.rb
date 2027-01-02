class Admin::Campi::SpacesController < Admin::Campi::BaseController
  before_action :set_space, only: [ :show, :edit, :update, :destroy ]
  before_action :set_form_options, only: [ :new, :create, :edit, :update ]
  helper_method :space_kind

  def index
    @filters = Admin::SpaceFiltersForm.new(campus: @campus, **filter_params)
    @spaces = Admin::CampusSpacesQuery.new(filters: @filters).call
    @campus_has_spaces = @campus.spaces.exists?
  end

  def show
  end

  def new
    @space = @campus.spaces.new
  end

  def create
    @space = @campus.spaces.new(space_params)

    if @space.save_audited(author: Current.user)
      redirect_to admin_campus_space_path(@campus, @space), success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    @space.assign_attributes(space_params)

    if @space.save_audited(author: Current.user)
      redirect_to edit_admin_campus_space_path(@campus, @space), success: t(".success.#{space_kind}"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @space.destroy_with_responsibilities(author: Current.user)
      redirect_to (@space.parent ? admin_campus_space_path(@campus, @space.parent) : admin_campus_spaces_path(@campus)),
                  success: t(".success.#{space_kind}"), status: :see_other
    else
      redirect_to admin_campus_space_path(@campus, @space), alert: @space.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

    def set_space
      @space = @campus.spaces.find(params.expect(:id))
    end

    def space_kind
      @space.subspace? ? "subspace" : "space"
    end

    # Lazy relation of usage terms: only queried when a form is rendered, not on a successful redirect.
    # A space whose building was deactivated keeps it, so its own building is offered too.
    def set_form_options
      @buildings = @campus.buildings.active.or(@campus.buildings.where(id: @space&.building_id)).ordered_by_name
      @usage_terms = UsageTerm.ordered_by_title
    end

    # The campus comes from the URL and never changes. The status only changes through the
    # unavailability and deactivation actions. A subspace uses the building, the category and the usage
    # term of its parent.
    def space_params
      attributes = [ :name, :description, *Space::RESERVATION_RULES ]
      attributes += [ :building_id, :category, :usage_term_id ] unless @space&.subspace?
      params.expect(space: attributes)
    end

    # Filters sent in any other shape (a plain value, a list) are ignored instead of failing.
    def filter_params
      filters = params[:filters]
      return {} unless filters.is_a?(ActionController::Parameters)

      filters.permit(:name, :building, :category, :status).to_h.symbolize_keys
    end

    # Uses the saved name, so a rejected edit keeps the trail pointing to the space as it is.
    def set_breadcrumbs
      add_breadcrumb t("admin.campi.spaces.index.breadcrumb"), admin_campus_spaces_path(@campus)

      if @space&.persisted?
        parent = @space.parent
        add_breadcrumb parent.name, admin_campus_space_path(@campus, parent) if parent
        add_breadcrumb @space.name_in_database, (admin_campus_space_path(@campus, @space) unless action_name == "show")
      end
      add_breadcrumb t("admin.campi.spaces.new.breadcrumb") if action_name.in?(%w[ new create ])
      add_breadcrumb t("admin.campi.spaces.edit.breadcrumb") if action_name.in?(%w[ edit update ])
    end
end
