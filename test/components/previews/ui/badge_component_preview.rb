# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A short label on a record that flows in the text, such as a session's language or tag.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/agenda/slot_component.html.erb` (`info` for the language, `primary` for tags)
  class BadgeComponentPreview < ViewComponent::Preview
    # Labels in a session's line, as on the agenda.
    # @param tone select {{ DesignSystem.registry.values(:badge, :tone) }}
    # @param text text
    def default(tone: :primary, text: "遊戲設計")
      render_with_template(locals: { tone: tone.to_sym, text: })
    end
  end
end
