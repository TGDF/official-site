# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A heading at one of three sizes, in the text's colour or the primary one. The caller aligns,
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
