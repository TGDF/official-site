# frozen_string_literal: true

module Ui
  # @display theme admin
  class ImageFieldComponentPreview < ViewComponent::Preview
    def default
      render(Ui::ImageFieldComponent.new(url: ActionController::Base.helpers.image_path("sliders/slide_1.jpg"))) { |field| field.with_remove { "Remove" } }
    end
  end
end
