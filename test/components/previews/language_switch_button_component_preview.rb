# frozen_string_literal: true

# @display theme front
# The navigation link to the same page in the other language, named in that language.
# Shown in its real root, the opened navigation of a site with no page links or calls to action.
#
# - Level: Part of Navigation (alias for callers not yet moved; Navigation renders the switch itself)
# - Kind: Domain
# - Used in: none; app/components/navigation_component.html.erb draws the same link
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

  def render_in_navigation(locale)
    render_with_template(template: "navigation_component_preview/navigation",
                         locals: { current_site: Site.new(name: "TGDF"), locale:, primary_items: {}, secondary_items: [], open: true })
  end
end
