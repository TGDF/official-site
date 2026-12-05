# frozen_string_literal: true

module Ui
  # @display theme front
  # A full-width strip in the brand colour, behind a partner level name, a speaker's sessions or a
  # block of plans. It is an inverse tone scope, so what sits on it draws in its foreground. Its
  # padding says how much it holds.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: `app/components/partner_group_component.html.erb`, `app/components/plan_list_component.html.erb`,
  #   `app/views/speakers/show.html.erb`
  class BandComponentPreview < ViewComponent::Preview
    # A heading strip, as a partner level shows its name; a larger padding holds a section or a block.
    # @param padding select {{ %i[none heading part section] }}
    def default(padding: :heading)
      render(Ui::BandComponent.new(tag: :h2, padding: padding.to_sym)) { "Gold Partners" }
    end

    # The strip in the admin theme, which takes the admin's primary colour.
    # @display theme admin
    def admin
      render(Ui::BandComponent.new(padding: :part)) { "Gold Partners" }
    end
  end
end
