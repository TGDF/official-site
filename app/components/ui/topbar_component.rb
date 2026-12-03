# frozen_string_literal: true

module Ui
  # The bar across the top of the admin content area.
  class TopbarComponent < ViewComponent::Base
    def call
      tag.header(class: "flex h-16 items-center border-b border-border bg-card px-6") do
        tag.div(content, class: "flex w-full items-center justify-between")
      end
    end
  end
end
