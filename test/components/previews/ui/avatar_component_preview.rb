# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A round picture of a person, such as the signed-in administrator.
  #
  # - Level: Element
  # - Kind: Media
  # - Used in: `app/views/admin/shared/_header.html.erb`
  class AvatarComponentPreview < ViewComponent::Preview
    # An administrator's Gravatar at the size the admin header asks for.
    def default
      render(Ui::AvatarComponent.new(src: AdminUser.new(email: "admin@example.com").avatar(size: 32)))
    end
  end
end
