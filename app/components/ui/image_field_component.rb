# frozen_string_literal: true

module Ui
  # An image upload: the file input, then the attached image above its remove control.
  class ImageFieldComponent < ViewComponent::Base
    renders_one :remove

    def initialize(url: nil)
      super()
      @url = url
    end
  end
end
