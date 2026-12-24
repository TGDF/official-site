# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # The bare ground a part sits on: its fill, edge, corners and padding.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: admin pages and the agenda editor's sessions (`raised`), the sidebar (`flat`), breadcrumbs,
  #   agenda slots and rooms (`muted`), speaker, partner and game cards (`outline`), ticket cards
  #   (`outline_strong`), the editor's tray (`dashed`), a news picture's date (`highlight`)
  class SurfaceComponentPreview < ViewComponent::Preview
    # The state each interaction is drawn in while it happens.
    UNDERWAY = {
      selectable: { aria: { selected: true } }, draggable: { data: { dragging: "" } }, reorderable: { data: { dragging: "" } },
      resizable: { data: { resizing: "" } }, drop_target: { data: { active: "" } }
    }.freeze

    # Each surface; left empty, the shape and padding are the variant's own.
    # @param variant select {{ DesignSystem.registry.values(:surface, :variant) }}
    # @param shape select {{ DesignSystem.registry.values(:surface, :shape) }}
    # @param padding select {{ DesignSystem.registry.values(:surface, :padding) }}
    def default(variant: :raised, shape: nil, padding: :lg)
      render(Ui::SurfaceComponent.new(variant: variant.to_sym, shape: shape.presence&.to_sym, padding: padding.to_sym)) { "內容" }
    end

    # What a person may do with a surface: selected, dragged, moved in its row, resized, or about to
    # take what is dropped. Turn it off to see the surface at rest.
    # @display theme admin
    # @param interactions select {{ DesignSystem.registry.values(:surface, :interactions) }}
    # @param underway toggle
    def interactions(interactions: :selectable, underway: true)
      state = underway ? UNDERWAY.fetch(interactions.to_sym) : {}
      render(Ui::SurfaceComponent.new(interactions: interactions.to_sym, tabindex: 0, **state)) { "開幕" }
    end

    # A word longer than the surface breaks inside it instead of running past it.
    def long_word
      render(Ui::SurfaceComponent.new) { "https://example.com/#{"a" * 160}" }
    end
  end
end
