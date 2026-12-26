# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # The bare ground a part sits on: its fill, edge and padding.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: admin pages (`outline`), session, news, partner and game cards and agenda slots (`muted`), ticket
  #   cards (`offset`)
  class SurfaceComponentPreview < ViewComponent::Preview
    # A surface at each fill and padding.
    # @param variant select {{ DesignSystem.registry.values(:surface, :variant) }}
    # @param padding select {{ DesignSystem.registry.values(:surface, :padding) }}
    def default(variant: :outline, padding: :md)
      render(Ui::SurfaceComponent.new(variant: variant.to_sym, padding: padding.to_sym)) { "內容" }
    end

    # An outline surface with nothing in it yet, dashed as a place to add to.
    def empty
      render(Ui::SurfaceComponent.new(variant: :outline, padding: :md, data: { empty: "" })) { "還沒有內容" }
    end

    # A session running now, inside the year's dark outline.
    def current_time
      render(Ui::SurfaceComponent.new(variant: :muted, padding: :md, aria: { current: "time" })) { "進行中的場次" }
    end

    # A word longer than the surface breaks inside it instead of running past it.
    def long_word
      render(Ui::SurfaceComponent.new(padding: :md)) { "https://example.com/#{"a" * 160}" }
    end
  end
end
