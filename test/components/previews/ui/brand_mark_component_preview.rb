# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # The round mark in front of the site's name: the Avatar without a picture, kept for callers
  # not yet moved to `Ui::AvatarComponent`.
  #
  # - Level: Atom (alias of Avatar)
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_sidebar.html.erb` (the site switcher's trigger)
  class BrandMarkComponentPreview < ViewComponent::Preview
    # The mark, which takes no options.
    def default
      render(Ui::BrandMarkComponent.new)
    end
  end
end
