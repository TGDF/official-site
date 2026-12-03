# frozen_string_literal: true

module Ui
  # @display theme front
  class SectionComponentPreview < ViewComponent::Preview
    def default
      render(Ui::SectionComponent.new(title: "最新<span class=\"text-primary\">消息</span>", level: 2)) { "Section content" }
    end
  end
end
