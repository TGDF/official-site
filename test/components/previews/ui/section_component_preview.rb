# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # @display theme front
  # A front-page section under a centred heading whose title may carry highlight markup.
  #
  # - Level: Organism
  # - Kind: Frames
  # - Used in: app/components/plan_list_component.html.erb, app/views/pages/index/_about.html.erb,
  #   app/views/pages/index/_news.html.erb, app/views/pages/index/_partner.html.erb, and 1 more
  class SectionComponentPreview < ViewComponent::Preview
    # A section whose title highlights a word, as the translations write it.
    # @param title text
    def default(title: "最新<span class=\"text-primary\">消息</span>")
      render(Ui::SectionComponent.new(title:, level: 2)) { "Section content" }
    end

    # A plain title without highlight markup.
    def plain_title
      render(Ui::SectionComponent.new(title: "講者", level: 1)) { "Section content" }
    end
  end
end
