# frozen_string_literal: true

# Answers the requests that raise, as Rails' `exceptions_app`. An address no route knows gets the year's
# own page in the language its path names; every other error gets the static page in public/, which stands
# when the application does not.
module ErrorPages
  LANG = %r{\A/(#{I18n.available_locales.join("|")})(?=/|\z)}

  def self.call(env)
    request = ActionDispatch::Request.new(env)
    path = request.get_header("action_dispatch.original_path").to_s
    return ActionDispatch::PublicExceptions.new(Rails.public_path).call(env) unless front?(request, path)

    # The page has no address of its own, so its links to the other language lead to the home page.
    request.path_parameters = { controller: "pages", action: "index", lang: path[LANG, 1] }.compact
    PagesController.action(:not_found).call(env)
  end

  def self.front?(request, path)
    request.path_info == "/404" && request.format&.html? && !path.start_with?("/admin")
  end
  private_class_method :front?
end
