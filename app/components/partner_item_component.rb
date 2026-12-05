# frozen_string_literal: true

# A partner, laid out for where it is shown (`layout:`). As a card it frames its logo, its name
# linking to the partner and its description; as a logo it shows the logo alone, linking to the
# partner, at the size the home page's grid of logos takes.
class PartnerItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :item

  delegate_missing_to :@item

  def initialize(item:, layout: :card)
    super()
    @item = item
    @layout = layout
  end

  def logo?
    @layout == :logo
  end
end
