# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  #
  # The mark standing for the site beside its name.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_sidebar.html.erb` (the site switcher)
  class SiteMarkComponentPreview < ViewComponent::Preview
    # The mark by itself, in the admin's primary colour.
    def default
      render(Ui::SiteMarkComponent.new)
    end
  end
end
