# frozen_string_literal: true

module Ui
  # The site's mark is the Avatar without a picture, `Ui::AvatarComponent.new`.
  # Alias for callers not yet moved.
  class BrandMarkComponent < ViewComponent::Base
    def call
      render AvatarComponent.new
    end
  end
end
