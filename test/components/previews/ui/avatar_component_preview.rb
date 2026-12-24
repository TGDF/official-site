# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  #
  # A round picture of a person. Given a callable source, it asks for its 1x and 2x pictures.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_header.html.erb` (the account menu)
  class AvatarComponentPreview < ViewComponent::Preview
    # An administrator's Gravatar, with a 2x source for sharp screens.
    def default
      user = AdminUser.new(email: "admin@example.com")
      render(Ui::AvatarComponent.new(src: ->(size) { user.avatar(size:) }))
    end
  end
end
