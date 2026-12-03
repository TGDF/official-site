# frozen_string_literal: true

# @display theme front
# The navigation link to the same page in the other language.
#
# - Level: Part of Navigation
# - Kind: Domain
# - Used in: app/components/navigation_component.html.erb
class LanguageSwitchButtonComponentPreview < ViewComponent::Preview
  # A Chinese page, linking to English.
  def default
    render_in_navigation(:"zh-TW")
  end

  # An English page, linking to Chinese.
  def english
    render_in_navigation(:en)
  end

  private

  def render_in_navigation(current_locale)
    render_with_template(template: "language_switch_button_component_preview/navigation", locals: { current_locale: })
  end
end
