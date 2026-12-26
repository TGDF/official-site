# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # A front-page section under its header.
  #
  # - Level: Organism
  # - Kind: Frames
  # - Used in: app/components/plan_list_component.html.erb, app/views/pages/index/_about.html.erb,
  #   app/views/pages/index/_news.html.erb, app/views/pages/index/_partner.html.erb, and 4 more
  class SectionComponentPreview < ViewComponent::Preview
    # A title over its content.
    # @param title text
    def default(title: "最新消息")
      render(Ui::SectionComponent.new(title:, level: 2)) { "這裡放區塊的內容。" }
    end

    # A page to read, its title beside its text from lg.
    # @param title text
    def split(title: "守則內容")
      render(Ui::SectionComponent.new(title:, level: 2, layout: :split)) { "與會者在被要求停止騷擾行為時，請即刻遵守並停止該行為。" }
    end

    # A figure to the page's end edge, with the title and the content on a panel over it.
    def with_figure
      render_with_template
    end
  end
end
