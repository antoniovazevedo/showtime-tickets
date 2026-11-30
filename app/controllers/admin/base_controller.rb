class Admin::BaseController < ApplicationController
  http_basic_authenticate_with name: "admin", password: Rails.env.production? ? ENV.fetch("ADMIN_PASSWORD") : "secret"
end
