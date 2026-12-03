# frozen_string_literal: true

module Ui
  # @display theme front
  class BreadcrumbComponentPreview < ViewComponent::Preview
    def default
      crumb = Struct.new(:text, :url, :current?)
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ crumb.new("首頁", "#", false), crumb.new("講者", "#", true) ]))
    end
  end
end
