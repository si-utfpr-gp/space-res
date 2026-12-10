# The texts that show a user in the administrative area.
class Admin::UserPresenter
  def initialize(user)
    @user = user
  end

  # With the campus, since departments of different campi may share a name.
  def department_name
    department = @user.department
    return I18n.t("admin.users.index.no_department") if department.nil?

    I18n.t("admin.users.department_with_campus", department: department.name, campus: department.campus.name)
  end
end
