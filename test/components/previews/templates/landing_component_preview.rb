# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme front
  # A front page: a visually hidden h1 naming it, then sections one after another. Each section is
  # placed by its width, in the page's container, inset by the gutter or across the full width as a
  # strip, and spaced from its neighbours by its rhythm, so a page writes no margin.
  #
  # - Level: Template
  # - Used in: every front page but a news article and a speaker: app/views/pages, news/index,
  #   speakers/index, sponsors, agendas, night_market and indie_spaces
  class LandingComponentPreview < ViewComponent::Preview
    # A section in the container, then a strip placed by the chosen width, both at the chosen rhythm.
    # @param width select {{ DesignSystem.registry.values(:landing, :width) }}
    # @param rhythm select {{ DesignSystem.registry.values(:landing, :rhythm) }}
    def default(width: :full, rhythm: :section)
      render_with_template(locals: { width: width.to_sym, rhythm: rhythm.to_sym })
    end
  end
end
