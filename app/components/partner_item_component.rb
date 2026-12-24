# frozen_string_literal: true

# A partner in its level: a framed card of its logo, its name linking to the partner and its description.
class PartnerItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :item

  delegate_missing_to :@item

  def initialize(item:)
    super()
    @item = item
  end
end
