# frozen_string_literal: true

require_relative "../preview_images"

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
    include PreviewImages

    # The surfaces each site draws: a record or a form, the page's sidebar, a slot, a card, a mark on an image.
    USES = {
      admin: {
        list: { variant: :raised, shape: :rounded, padding: :lg }, form: { variant: :raised, shape: :rounded, padding: :xl },
        session: { variant: :raised, shape: :rounded, padding: :compact }, sidebar: { variant: :flat, shape: :square, padding: :none },
        breadcrumb: { variant: :muted, shape: :square, padding: :md }, agenda_room: { variant: :muted, shape: :rounded, padding: :sm },
        agenda_tray: { variant: :dashed, shape: :rounded, padding: :sm }, agenda_hint: { variant: :dashed, shape: :rounded, padding: :compact }
      },
      front: {
        agenda_slot: { variant: :muted, shape: :square, padding: :md }, record_card: { variant: :outline, shape: :rounded, padding: :none },
        partner_card: { variant: :outline, shape: :rounded, padding: :lg }, plan_card: { variant: :outline_strong, shape: :square, padding: :xl },
        news_date: { variant: :highlight, shape: :square, padding: :md }
      }
    }.freeze

    # The state each interaction is drawn in while it happens.
    UNDERWAY = {
      selectable: { aria: { selected: true } }, draggable: { data: { dragging: "" } }, reorderable: { data: { dragging: "" } },
      resizable: { data: { resizing: "" } }, drop_target: { data: { active: "" } }
    }.freeze

    # Each surface the admin draws, by where it is used.
    # @display theme admin
    # @param use select {{ Ui::SurfaceComponentPreview::USES[:admin].keys }}
    def default(use: :list)
      render(Ui::SurfaceComponent.new(**USES[:admin].fetch(use.to_sym))) { "內容" }
    end

    # Each surface the front draws, by where it is used. A record's card has no padding, so its picture fills it.
    # @display theme front
    # @param use select {{ Ui::SurfaceComponentPreview::USES[:front].keys }}
    def front(use: :record_card)
      render_with_template(locals: { use: use.to_sym, surface: USES[:front].fetch(use.to_sym), speaker: with_image(Speaker.new, :avatar) })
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
