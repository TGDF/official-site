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
  # - Used in: speaker cards and page (`speaker_list_item_component`, `speakers/show`), partner logos
  #   and cards, game cards, news thumbnails, the navigation logo, slider and about banners
  #   (`width: :full`), and `Ui::ImageFieldComponent`
  class ImageComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A speaker avatar at the 270px variant; full width stretches it across its frame, as banners do.
    # @param width select {{ Ui::ImageComponent::WIDTHS.keys }}
    # @param align select {{ Ui::ImageComponent::ALIGNS.keys }}
    def default(width: :variant, align: :start)
      render(Ui::ImageComponent.new(record: with_image(Speaker.new, :avatar), field: :avatar, variant: :v1,
                                    width: width.to_sym, align: align.to_sym))
    end

    # A banner across its container, as the slider and the home page's about image.
    def banner
      render(Ui::ImageComponent.new(record: with_image(Slider.new, :image), field: :image, variant: :large, width: :full))
    end
  end
end
