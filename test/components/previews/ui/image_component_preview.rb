# frozen_string_literal: true

require_relative "../preview_images"

module Ui
  # @logical_path atoms
  # An attached image drawn at the size of the variant it serves. Its box comes from the
  # variant, so no container stretches it; a narrower container scales it down. Full width
  # is for banners that span their container.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: speaker cards and page (`speaker_item_component`, `speakers/show`), partner logos
  #   and cards, game cards, news thumbnails, the navigation logo, slider and about banners
  #   (`width: :full`), `Ui::ImageFieldComponent`, and the sliders table (`admin/sliders/_slider`)
  class ImageComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A speaker avatar at the 270px variant; full width stretches it across its frame, as banners do.
    # @param width select {{ DesignSystem.registry.values(:image, :width) }}
    def default(width: :variant)
      render(Ui::ImageComponent.new(record: with_image(Speaker.new, :avatar), field: :avatar, variant: :v1, width: width.to_sym))
    end

    # A banner across its container, as the slider and the home page's about image.
    # @display theme front
    def banner
      render(Ui::ImageComponent.new(record: with_image(Slider.new, :image), field: :image, variant: :large, width: :full))
    end

    # A slider's preview in the admin's table, at its own 144x64 variant.
    # @display theme admin
    def preview
      render(Ui::ImageComponent.new(record: with_image(Slider.new, :image), field: :image, variant: :preview))
    end
  end
end
