# frozen_string_literal: true

module Ui
  # @display theme admin
  # Links that switch between views of one page, such as the locale a translated record is edited in.
  # It fills the width of the admin page it heads.
  #
  # - Level: Component
  # - Kind: Navigation
  # - Used in: app/helpers/admin/page_helper.rb
  class SegmentedNavComponentPreview < ViewComponent::Preview
    # The two content locales; `current` picks the one being edited.
    # @param current select [zh-TW, en]
    def default(current: "zh-TW")
      render(Ui::SegmentedNavComponent.new(label: "內容語言")) do |nav|
        %w[zh-TW en].each do |locale|
          nav.with_item(href: "#", current: locale == current) { locale.upcase }
        end
      end
    end
  end
end
