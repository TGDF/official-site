# frozen_string_literal: true

# PartnerGroup: the partners of one level under its name on the primary strip.
class PartnerGroupComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :group

  delegate_missing_to :@group

  def initialize(group:)
    super()
    @group = group
  end
end
