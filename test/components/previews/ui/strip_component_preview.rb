# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A full-width strip in the brand, secondary or muted colour, at three heights of space above and below.
  # The brand and secondary ones are an inverse tone scope, so what sits on them draws in their foreground.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: partner levels, a speaker's sessions, ticket plans, agenda times and the breadcrumb
  class StripComponentPreview < ViewComponent::Preview
    # A strip at each tone and size, its content in the page's container.
    # @param tone select {{ DesignSystem.registry.values(:strip, :tone) }}
    # @param size select {{ DesignSystem.registry.values(:strip, :size) }}
    def default(tone: :brand, size: :sm)
      render_with_template(locals: { tone: tone.to_sym, size: size.to_sym })
    end

    # Two times of the agenda: the second runs now, so it turns from the secondary to the brand colour.
    def current_time
      render_with_template
    end
  end
end
