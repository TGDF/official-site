# frozen_string_literal: true

# A partner in its level: its logo in a frame hung off the corner of a quiet card, its name linking to the
# partner and its description. A `wide` one takes the level's whole row, its logo beside its text.
class PartnerItemComponent < ViewComponent::Base
  include LooksHelper

  delegate_missing_to :@item

  def initialize(item:, wide: false)
    super()
    @item = item
    @wide = wide
    @axes = { wide: }
  end
end
