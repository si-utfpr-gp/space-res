# The texts that show a user in the administrative area.
class Admin::UserPresenter
  def initialize(user)
    @user = user
  end

  def department_name
    @user.department&.name || I18n.t("admin.users.index.no_department")
  end
end
