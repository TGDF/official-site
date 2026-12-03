# frozen_string_literal: true

module Ui
  # A panel on the page: an optional title and description above its content.
  class CardComponent < ViewComponent::Base
    def initialize(title: nil, description: nil)
      super()
      @title = title
      @description = description
    end
  end
end
