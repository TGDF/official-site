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
    # A heading strip, as a partner level shows its name; a larger padding holds a section or a block.
    # @param variant select {{ DesignSystem.registry.values(:strip, :variant) }}
    # @param padding select {{ DesignSystem.registry.values(:strip, :padding) }}
    def default(variant: :brand, padding: :heading)
      render(Ui::StripComponent.new(tag: :h2, variant: variant.to_sym, padding: padding.to_sym)) { "Gold Partners" }
    end

    # An agenda start time while its slots run: marked as the current time, the strip turns to the brand colour.
    def current_time
      render(Ui::StripComponent.new(variant: :secondary, padding: :heading, aria: { current: "time" })) { "13:30" }
    end
  end
end
