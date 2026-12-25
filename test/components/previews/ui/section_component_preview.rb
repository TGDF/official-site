# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # A front-page section under a centred heading with a part of its title in the primary colour.
  #
  # - Level: Organism
  # - Kind: Frames
  # - Used in: app/components/plan_list_component.html.erb, app/views/pages/index/_about.html.erb,
  #   app/views/pages/index/_news.html.erb, app/views/pages/index/_partner.html.erb, and 1 more
  class SectionComponentPreview < ViewComponent::Preview
    # The part of the title given as the highlight takes the primary colour.
    # @param title text
    # @param highlight text
    def default(title: "最新消息", highlight: "消息")
      render(Ui::SectionComponent.new(title:, highlight:, level: 2)) { "這裡放區塊的內容。" }
    end

    # A figure across the page, with the content as prose under it.
    def with_figure
      render_with_template
    end
  end
end
