# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A short label on a record that flows in the text, such as a session's language or tag.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/agenda/slot_component.html.erb` (rooms, language and tags)
  class BadgeComponentPreview < ViewComponent::Preview
    # Labels in a session's line, as on the agenda.
    # @param text text
    # @param tone select {{ DesignSystem.registry.values(:badge, :tone) }}
    # @param icon text
    def default(text: "EN → ZH", tone: :secondary, icon: "languages")
      render_with_template(locals: { text:, tone: tone.to_sym, icon: icon.presence })
    end
  end
end
