# frozen_string_literal: true

# Alias for callers not yet moved: a partner's logo alone is PartnerItemComponent's logo layout.
class PartnerLogoComponent < ViewComponent::Base
  with_collection_parameter :partner

  def initialize(partner:)
    super()
    @partner = partner
  end

  def call
    render PartnerItemComponent.new(item: @partner, layout: :logo)
  end
end
