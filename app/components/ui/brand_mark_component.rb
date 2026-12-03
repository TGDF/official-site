# frozen_string_literal: true

module Ui
  # The round mark in front of the site's name. It is phrasing content, so it may sit in a button.
  class BrandMarkComponent < ViewComponent::Base
    def call
      tag.span(class: "flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-primary") do
        tag.span(class: "block h-3.5 w-3.5 rounded-full bg-primary-foreground")
      end
    end
  end
end
