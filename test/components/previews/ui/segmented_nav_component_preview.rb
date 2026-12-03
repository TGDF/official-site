# frozen_string_literal: true

module Ui
  # @display theme admin
  class SegmentedNavComponentPreview < ViewComponent::Preview
    def default
      render(Ui::SegmentedNavComponent.new(label: "Content locale")) do |nav|
        nav.with_item(href: "#", current: true) { "ZH-TW" }
        nav.with_item(href: "#") { "EN" }
      end
    end
  end
end
