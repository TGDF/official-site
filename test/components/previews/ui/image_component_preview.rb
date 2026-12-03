# frozen_string_literal: true

require_relative "../preview_images"

module Ui
  # @display theme front
  #
  # An attached image drawn at the size of the variant it serves. Its box comes from the
  # variant, so no container stretches it; a narrower container scales it down. Full width
  # is for banners that span their container.
  #
  # - Level: Element
  # - Kind: Media
  class ImageComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A speaker avatar at the 270px variant.
    # @param width select {{ Ui::ImageComponent::WIDTHS.keys }}
    # @param align select {{ Ui::ImageComponent::ALIGNS.keys }}
    def default(width: :variant, align: :start)
      render(Ui::ImageComponent.new(record: with_image(Speaker.new, :avatar), field: :avatar, variant: :v1,
                                    width: width.to_sym, align: align.to_sym))
    end
  end
end
