# frozen_string_literal: true

module Ui
  # The mark standing for the site beside its name in the admin: a square in the year's bright colour.
  # It is phrasing content, so it may sit in a button.
  class SiteMarkComponent < ViewComponent::Base
    include LooksHelper

    def call = tag.span(class: look(:site_mark))
  end
end
