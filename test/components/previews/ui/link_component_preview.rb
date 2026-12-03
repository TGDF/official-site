# frozen_string_literal: true

module Ui
  class LinkComponentPreview < ViewComponent::Preview
    # @param variant select { choices: [underline, emphasis] }
    def default(variant: :underline)
      render(Ui::LinkComponent.new(href: "#", variant: variant.to_sym)) { "Read more" }
    end
  end
end
