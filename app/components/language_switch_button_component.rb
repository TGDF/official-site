# frozen_string_literal: true

# Alias for callers not yet moved: NavigationComponent renders the language switch itself.
# The navigation link to the same page in the other language, named in that language.
class LanguageSwitchButtonComponent < ViewComponent::Base
  def initialize(current_locale:)
    super()
    @target_locale = NavigationComponent.other_locale(current_locale)
  end

  def call
    render Ui::NavItemComponent.new(name: t("locale.name.#{@target_locale}"), path: url_for(lang: @target_locale))
  end
end
