# frozen_string_literal: true

module Ui
  # A short label on a record, such as a session's language or tag.
  #
  # - Level: Element
  # - Kind: Text
  # - Used in: `app/components/agenda_session_component.html.erb`
  class BadgeComponentPreview < ViewComponent::Preview
    # A session tag in the primary colour, the component's default.
    # @param variant select {{ Ui::BadgeComponent::VARIANTS.keys }}
    # @param text text
    def default(variant: :primary, text: "Game design")
      render(Ui::BadgeComponent.new(variant: variant.to_sym)) { text }
    end
  end
end
