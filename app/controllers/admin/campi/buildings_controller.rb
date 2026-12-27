class Admin::Campi::BuildingsController < Admin::Campi::BaseController
  before_action :set_building, only: [ :edit, :update, :destroy ]

  def index
    @buildings = @campus.buildings.ordered_by_name
    @ids_with_history = Building.ids_with_history(@buildings)
  end

  def new
    @building = @campus.buildings.new
  end

  def create
    @building = @campus.buildings.new(building_params)

    if @building.save_audited(author: Current.user)
      redirect_to admin_campus_buildings_path(@campus), success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    @building.assign_attributes(building_params)

    if @building.save_audited(author: Current.user)
      redirect_to edit_admin_campus_building_path(@campus, @building), success: t(".success"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    spaces = Admin::BuildingDeletionPresenter.new(@building).summary

    if @building.delete_audited(expected_space_ids: seen_space_ids, author: Current.user)
      message = spaces ? t(".success_with_spaces", spaces: spaces) : t(".success")
      redirect_to admin_campus_buildings_path(@campus), success: message, status: :see_other
    else
      redirect_to admin_campus_buildings_path(@campus), alert: @building.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

    def set_building
      @building = @campus.buildings.find(params.expect(:id))
    end

    # The campus comes from the URL and never changes, so it is not a parameter.
    def building_params
      params.expect(building: [ :name ])
    end

    # The spaces and subspaces listed when the administrator confirmed the deletion.
    def seen_space_ids
      params.permit(space_ids: []).fetch(:space_ids, []).map(&:to_i)
    end

    def set_breadcrumbs
      add_breadcrumb t("admin.campi.buildings.index.breadcrumb"), admin_campus_buildings_path(@campus)
      add_breadcrumb t("admin.campi.buildings.new.breadcrumb") if action_name.in?(%w[ new create ])
      add_breadcrumb t("admin.campi.buildings.edit.breadcrumb") if action_name.in?(%w[ edit update ])
    end
end
