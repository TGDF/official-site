# frozen_string_literal: true

# A control whose attribute failed validation is marked aria-invalid, which the design system
# draws as its invalid state, instead of being wrapped in a div that breaks the field's layout.
Rails.application.config.action_view.field_error_proc = proc do |html_tag, _instance|
  fragment = Nokogiri::HTML5::DocumentFragment.parse(html_tag)
  control = fragment.at_css("input:not([type=hidden]), select, textarea")
  next html_tag unless control

  control["aria-invalid"] = "true"
  fragment.to_html.html_safe # rubocop:disable Rails/OutputSafety -- the tag Rails built, with one attribute added
end
