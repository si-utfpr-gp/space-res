class Admin::Campi::InstitutionalSchedulesController < Admin::Campi::BaseController
  def show
    load_schedule
  end

  def update
    if InstitutionalScheduleSlot.replace_all(submitted_slots, campus: @campus, author: Current.user)
      redirect_to admin_campus_institutional_schedule_path(@campus, day: params[:day].presence),
                  success: t(".success"), status: :see_other
    else
      load_schedule
      flash.now[:alert] = t(".unknown_slot")
      render :show, status: :unprocessable_content
    end
  end

  private

    def load_schedule
      @marked = InstitutionalScheduleSlot.pluck(:weekday, :period).to_set
      # The day open where the seven do not fit, as on phones.
      @day = InstitutionalScheduleSlot::WEEKDAYS.find { |weekday| weekday.to_s == params[:day] } || InstitutionalScheduleSlot::WEEKDAYS.first
    end

    # "1-M1" is the first period of Monday. Nothing marked sends no slots: it clears the schedule.
    def submitted_slots
      params.permit(slots: []).fetch(:slots, []).map do |slot|
        weekday, period = slot.split("-", 2)
        [ Integer(weekday, exception: false), period ]
      end
    end

    def set_breadcrumbs
      add_breadcrumb t("admin.campi.institutional_schedules.show.breadcrumb"), admin_campus_institutional_schedule_path(@campus)
    end
end
