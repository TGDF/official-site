# frozen_string_literal: true

# A partner's logo in its frame, as wide as its place. A `linked` one stands alone, as in the home page's
# grid: it names the partner and opens it.
class PartnerLogoComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :item

  delegate_missing_to :@item

  def initialize(item:, linked: false)
    super()
    @item = item
    @linked = linked
  end

  private

  def logo(alt: "")
    render(Ui::SurfaceComponent.new(padding: :sm)) do
      render(Ui::ImageComponent.new(record: @item, field: :logo, variant: :v1, width: :full, alt:, class: look(:partner_logo)))
    end
  end
end
