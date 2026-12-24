# frozen_string_literal: true

# A partner's logo alone, linking to the partner, at the size the home page's grid of logos takes.
class PartnerLogoComponent < ViewComponent::Base
  with_collection_parameter :item

  delegate_missing_to :@item

  def initialize(item:)
    super()
    @item = item
  end
end
