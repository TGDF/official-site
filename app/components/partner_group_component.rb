# frozen_string_literal: true

# PartnerGroup: the partners of one level under its name, two to a row. A partner alone in its level, or
# with a long description, takes a whole row.
class PartnerGroupComponent < ViewComponent::Base
  include LooksHelper

  LONG_DESCRIPTION = 400

  with_collection_parameter :group

  delegate_missing_to :@group

  def initialize(group:)
    super()
    @group = group
  end

  private

  def wide?(item) = items.one? || item.description&.to_plain_text.to_s.length > LONG_DESCRIPTION
end
