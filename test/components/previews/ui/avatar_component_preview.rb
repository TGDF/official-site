# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  #
  # A round picture of a person or the site. Given a callable source, it asks for its 1x and
  # 2x pictures; without a picture it draws the site's mark.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_header.html.erb` (the account menu),
  #   `app/views/admin/shared/_sidebar.html.erb` (the site switcher)
  class AvatarComponentPreview < ViewComponent::Preview
    # An administrator's Gravatar, with a 2x source for sharp screens.
    def default
      user = AdminUser.new(email: "admin@example.com")
      render(Ui::AvatarComponent.new(src: ->(size) { user.avatar(size:) }))
    end

    # The site's mark, in front of the site's name in the sidebar.
    def site
      render(Ui::AvatarComponent.new)
    end

    # The site's mark in the front theme's primary colour.
    # @display theme front
    def front
      render(Ui::AvatarComponent.new)
    end
  end
end
