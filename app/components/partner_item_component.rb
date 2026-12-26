# frozen_string_literal: true

# A partner in its level: its logo in a frame hung off the corner of a quiet card, its name and its
# description. The card reaches below the logo as well, so one without a description still reads as shifted.
# The whole card opens the partner, under any link of the description. A `wide` one takes the level's whole
# row, its logo beside its text.
class PartnerItemComponent < ViewComponent::Base
  include LooksHelper

  delegate_missing_to :@item

  def initialize(item:, wide: false)
    super()
    @item = item
    @wide = wide
  end
end
