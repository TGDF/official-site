# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme front
  # A full-width strip in the brand colour, behind a partner level name, a speaker's sessions or a
  # block of plans, or in the secondary colour behind an agenda start time. It is an inverse tone
  # scope, so what sits on it draws in its foreground. Its padding says how much it holds.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: `app/components/partner_group_component.html.erb`, `app/components/plan_list_component.html.erb`,
  #   `app/views/speakers/show.html.erb`, `app/components/agenda/day_component.html.erb`
  class StripComponentPreview < ViewComponent::Preview
    # The strips the front draws, by what they hold.
    USES = {
      front: {
        partner_level: { variant: :brand, padding: :heading }, sessions: { variant: :brand, padding: :part },
        plans: { variant: :brand, padding: :section }, agenda_time: { variant: :secondary, padding: :heading }
      }
    }.freeze

    # What each strip holds; the wide ones keep it in the page's container.
    HOLDS = { partner_level: "Gold Partners", sessions: "講者的議程列表", plans: "票券方案的卡片", agenda_time: "13:00" }.freeze

    # Each strip, by what it holds.
    # @param use select {{ Ui::StripComponentPreview::USES[:front].keys }}
    def default(use: :partner_level)
      render_with_template(locals: { strip: USES[:front].fetch(use.to_sym), text: HOLDS.fetch(use.to_sym) })
    end

    # Two agenda start times: the second runs now, so it turns from the secondary to the brand colour.
    def current_time
      render_with_template
    end
  end
end
