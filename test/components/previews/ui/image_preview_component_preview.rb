# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A small preview of an uploaded image, 64px high and as wide as its proportions make it.
  #
  # - Level: Element
  # - Kind: Media
  # - Used in: `app/components/ui/image_field_component.html.erb`, `app/views/admin/sliders/_slider.html.erb`
  class ImagePreviewComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A slider's thumbnail, as in the sliders table.
    def default
      render(Ui::ImagePreviewComponent.new(src: with_image(Slider.new, :image).image_url(:thumb), alt: ""))
    end
  end
end
