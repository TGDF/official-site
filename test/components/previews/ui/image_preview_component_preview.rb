# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A slider's image in the admin's table, in the box of the slider's preview variant: the Image
  # atom, kept for callers not yet moved to `Ui::ImageComponent`.
  #
  # - Level: Atom (alias of Image)
  # - Kind: Media
  # - Used in: `app/views/admin/sliders/_slider.html.erb`
  class ImagePreviewComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A slider's thumbnail, as in the sliders table.
    def default
      render(Ui::ImagePreviewComponent.new(src: with_image(Slider.new, :image).image_url(:thumb), alt: ""))
    end
  end
end
