class Admin::Campi::Buildings::DeactivationsController < Admin::Campi::Buildings::BaseController
  def create
    if @building.deactivate(author: Current.user)
      redirect_to admin_campus_buildings_path(@campus), success: t(".success"), status: :see_other
    else
      redirect_to admin_campus_buildings_path(@campus), alert: @building.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def destroy
    @building.reactivate(author: Current.user)
    redirect_to admin_campus_buildings_path(@campus), success: t(".success"), status: :see_other
  end
end
