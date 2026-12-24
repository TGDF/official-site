# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme front
  # @display max_width 460px
  # A card outlined on the primary strip with a title, its body and an action at the foot, such as a ticket plan.
  #
  # - Level: Molecule
  # - Kind: Cards
  # - Used in: app/components/pass_component.html.erb, app/components/plan_component.html.erb,
  #   app/components/streaming_track_component.html.erb
  class OutlineCardComponentPreview < ViewComponent::Preview
    # A card with its action, centred or with only the title and action centred.
    # @param title text
    # @param centered toggle
    def default(title: "一般票", centered: true)
      render_with_template(locals: { title:, centered: })
    end
  end
end
