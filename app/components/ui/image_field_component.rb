# frozen_string_literal: true

module Ui
  # An image upload: the file input, then the attached image at its variant's size above its
  # remove control, one gap apart. Without an attachment only the file input shows.
  class ImageFieldComponent < ViewComponent::Base
    include LooksHelper

    renders_one :remove

    def initialize(record:, field:, variant:)
      super()
      @record = record
      @field = field
      @variant = variant
    end

    private

    def attached?
      @record.public_send(@field).attached?
    end
  end
end
