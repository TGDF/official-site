# frozen_string_literal: true

module Ui
  # A round picture of a person.
  class AvatarComponent < ViewComponent::Base
    def initialize(src:)
      super()
      @src = src
    end

    def call
      tag.div(class: "h-8 w-8 overflow-hidden rounded-full") do
        image_tag(@src, alt: "", class: "h-full w-full object-cover")
      end
    end
  end
end
