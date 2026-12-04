class Admin::Campi::DepartmentsController < Admin::Campi::BaseController
  before_action :set_department, only: [ :edit, :update, :destroy ]

  def index
    @departments = @campus.departments.ordered_by_name
  end

  def new
    @department = @campus.departments.new
  end

  def create
    @department = @campus.departments.new(department_params)

    if @department.save
      redirect_to admin_campus_departments_path(@campus), success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @department.update(department_params)
      redirect_to admin_campus_departments_path(@campus), success: t(".success"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @department.destroy
      redirect_to admin_campus_departments_path(@campus), success: t(".success"), status: :see_other
    else
      redirect_to admin_campus_departments_path(@campus), alert: @department.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

    def set_department
      @department = @campus.departments.find(params.expect(:id))
    end

    # The campus comes from the URL and never changes, so it is not a parameter.
    def department_params
      params.expect(department: [ :name ])
    end

    def campus_section
      :departments
    end

    def set_breadcrumbs
      super
      add_breadcrumb t("admin.campi.departments.index.breadcrumb"), admin_campus_departments_path(@campus)
      add_breadcrumb t("admin.campi.departments.new.breadcrumb") if action_name.in?(%w[ new create ])
      add_breadcrumb t("admin.campi.departments.edit.breadcrumb") if action_name.in?(%w[ edit update ])
    end
end
