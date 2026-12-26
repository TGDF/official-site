# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A full-width strip in the brand or muted colour, at three heights of space above and below, its bottom
  # right corner taken off as the bar naming a picture, or its bottom left as the ticket plans' ground.
  # The brand one is an inverse tone scope, so what sits on it draws in its foreground.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: the bar naming a speaker or a game, ticket plans
  class StripComponentPreview < ViewComponent::Preview
    # A strip at each tone and size, its content in the page's container.
    # @param tone select {{ DesignSystem.registry.values(:strip, :tone) }}
    # @param size select {{ DesignSystem.registry.values(:strip, :size) }}
    # @param cut select {{ DesignSystem.registry.values(:strip, :cut) }}
    def default(tone: :brand, size: :sm, cut: :none)
      render_with_template(locals: { tone: tone.to_sym, size: size.to_sym, cut: cut.to_sym })
    end

    # Two times of the agenda: the second runs now, so it turns from the brand to the secondary colour.
    def current_time
      render_with_template
    end
  end
end
