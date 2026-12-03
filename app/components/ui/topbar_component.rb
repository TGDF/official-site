# frozen_string_literal: true

module Ui
  # The bar across the top of the admin content area; its content lines up at the end.
  class TopbarComponent < ViewComponent::Base
    def call
      tag.header(content, class: "flex h-16 items-center justify-end gap-4 border-b border-border bg-card px-6")
    end
  end
end
