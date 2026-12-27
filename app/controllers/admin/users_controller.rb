class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [ :edit, :update ]
  before_action :set_campi_with_departments, only: [ :edit, :update ]

  def index
    @users = User.includes(department: :campus).ordered_by_name
  end

  def edit
  end

  def update
    if @user.update_audited(user_params, author: Current.user)
      redirect_to path_after_update, success: t(".success"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

    def set_user
      @user = User.find(params.expect(:id))
    end

    # Lazy relation: only queried when the form is rendered, not on a successful redirect. A user may
    # have a department of any campus until users are linked to campi and departments.
    def set_campi_with_departments
      @campi_with_departments = Campus.having_departments_ordered_by_name
    end

    # Who revokes their own administrator role can no longer open the list.
    def path_after_update
      @user == Current.user && !@user.admin? ? users_root_path : admin_users_path
    end

    # Only the role and the department: name, e-mail and password are never changed from here.
    def user_params
      params.expect(user: [ :role, :department_id ])
    end

    def set_breadcrumbs
      add_breadcrumb t("admin.users.index.breadcrumb"), admin_users_path
      add_breadcrumb t("admin.users.edit.breadcrumb") if action_name.in?(%w[ edit update ])
    end
end
