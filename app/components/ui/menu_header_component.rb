# frozen_string_literal: true

module Ui
  # Alias for callers not yet moved: a Menu draws its header part itself, so this passes the text through.
  class MenuHeaderComponent < ViewComponent::Base
    def call
      content
    end
  end
end
