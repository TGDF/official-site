# frozen_string_literal: true

module Ui
  # @display theme admin
  class AvatarComponentPreview < ViewComponent::Preview
    def default
      render(Ui::AvatarComponent.new(src: "https://www.gravatar.com/avatar/0?s=32&d=mp"))
    end
  end
end
