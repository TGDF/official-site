# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A record's state as a word behind a small square, filled or hollow.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/views/admin/news/_news.html.erb`
  class StatusIndicatorComponentPreview < ViewComponent::Preview
    # A state in effect (`success`) or not yet (`muted`).
    # @param tone select {{ DesignSystem.registry.values(:status_indicator, :tone) }}
    # @param text text
    def default(tone: :success, text: "已發布")
      render(Ui::StatusIndicatorComponent.new(tone: tone.to_sym)) { text }
    end
  end
end
