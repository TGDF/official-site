# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # The round mark in front of the site's name, sized by itself.
  #
  # - Level: Element
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_sidebar.html.erb` (the site switcher's trigger)
  class BrandMarkComponentPreview < ViewComponent::Preview
    # The mark, which takes no options.
    def default
      render(Ui::BrandMarkComponent.new)
    end
  end
end
