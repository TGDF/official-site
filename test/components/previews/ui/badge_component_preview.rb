# frozen_string_literal: true

module Ui
  class BadgeComponentPreview < ViewComponent::Preview
    # @param variant select { choices: [primary, info] }
    def default(variant: :primary)
      render(Ui::BadgeComponent.new(variant: variant.to_sym)) { "Game design" }
    end
  end
end
