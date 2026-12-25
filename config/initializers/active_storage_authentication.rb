# Rails leaves the file routes open: anyone could upload, and open a file by its link. They follow the
# rule of the other pages: nothing but the sign in works without authentication.
Rails.application.config.to_prepare do
  ActiveStorage::BaseController.include Authentication
end
