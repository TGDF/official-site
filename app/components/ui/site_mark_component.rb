# frozen_string_literal: true

module Ui
  # The mark standing for the site beside its name in the admin: a dot on the primary colour, as
  # large as an Avatar. It is phrasing content, so it may sit in a button.
  class SiteMarkComponent < ViewComponent::Base
    include LooksHelper

    def call = tag.span(tag.span(class: look(:site_mark, :dot)), class: look(:site_mark))
  end
end
