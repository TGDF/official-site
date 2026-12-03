# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A round 32px picture of a person. Given a callable source, it asks for its 1x and 2x pictures.
  #
  # - Level: Element
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_header.html.erb`
  class AvatarComponentPreview < ViewComponent::Preview
    # An administrator's Gravatar, with a 2x source for sharp screens.
    def default
      user = AdminUser.new(email: "admin@example.com")
      render(Ui::AvatarComponent.new(src: ->(size) { user.avatar(size:) }))
    end
  end
end
