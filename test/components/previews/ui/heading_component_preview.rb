# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A heading at one of four sizes, in the text's colour, the primary one or the muted one of what is
  # not announced yet. The caller aligns,
  # truncates or hides it.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: page headers, sections, cards, agenda slots and strips
  class HeadingComponentPreview < ViewComponent::Preview
    # A heading at each size and tone.
    # @param size select {{ DesignSystem.registry.values(:heading, :size) }}
    # @param tone select {{ DesignSystem.registry.values(:heading, :tone) }}
    # @param title text
    def default(size: :lg, tone: :inherit, title: "台北遊戲開發者論壇 TGDF")
      render(Ui::HeadingComponent.new(level: 2, size: size.to_sym, tone: tone.to_sym)) { title }
    end
  end
end
