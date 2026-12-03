# frozen_string_literal: true

module Ui
  # @display theme admin
  class ImagePreviewComponentPreview < ViewComponent::Preview
    def default
      render(Ui::ImagePreviewComponent.new(src: ActionController::Base.helpers.image_path("sliders/slide_1.jpg"), alt: ""))
    end
  end
end
