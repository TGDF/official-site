# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A short label on a record that flows in the text, such as a session's language or tag: a pill at
  # the label role.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/agenda_session_component.html.erb` (`info` for the language, `primary` for tags)
  class BadgeComponentPreview < ViewComponent::Preview
    # Labels in a session's line, as on the agenda.
    # @param variant select {{ Ui::BadgeComponent::VARIANTS.keys }}
    # @param text text
    def default(variant: :primary, text: "遊戲設計")
      render_with_template(locals: { variant: variant.to_sym, text: })
    end

    # The same labels in the admin theme, which a shared atom renders in as well.
    # @display theme admin
    # @param variant select {{ Ui::BadgeComponent::VARIANTS.keys }}
    def admin(variant: :info)
      render_with_template(template: "ui/badge_component_preview/default", locals: { variant: variant.to_sym, text: "zh-TW" })
    end
  end
end
