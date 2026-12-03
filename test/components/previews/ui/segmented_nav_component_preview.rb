# frozen_string_literal: true

module Ui
  # @display theme admin
  # Links that switch between views of one page, such as the locale a translated record is edited in.
  #
  # - Level: Component
  # - Kind: Navigation
  # - Used in: app/helpers/admin/page_helper.rb
  class SegmentedNavComponentPreview < ViewComponent::Preview
    # Two locales with the first one current.
    def default
      render(Ui::SegmentedNavComponent.new(label: "Content locale")) do |nav|
        nav.with_item(href: "#", current: true) { "ZH-TW" }
        nav.with_item(href: "#") { "EN" }
      end
    end
  end
end
