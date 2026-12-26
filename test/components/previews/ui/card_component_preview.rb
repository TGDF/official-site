# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display max_width 460px
  # A card on a plate shifted behind it: its title on a ribbon, its body and an action at the foot, such as a ticket.
  #
  # - Level: Molecule
  # - Kind: Cards
  # - Used in: app/components/pass_component.html.erb, app/components/plan_component.html.erb,
  #   app/components/streaming_track_component.html.erb
  class CardComponentPreview < ViewComponent::Preview
    # A card with its action, under a hatched rule across it.
    # @param title text
    def default(title: "一般票")
      render_with_template(locals: { title: })
    end
  end
end
