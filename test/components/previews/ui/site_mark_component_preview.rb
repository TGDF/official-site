# frozen_string_literal: true

module Ui
  # @logical_path atoms
  #
  # The mark standing for the site beside its name.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_sidebar.html.erb` (the site switcher)
  class SiteMarkComponentPreview < ViewComponent::Preview
    # The mark by itself, in the year's bright colour, on the brand strip as in the top bar.
    def default
      render(Ui::StripComponent.new(size: :sm)) { render(Ui::SiteMarkComponent.new) }
    end
  end
end
