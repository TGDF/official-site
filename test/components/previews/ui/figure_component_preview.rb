# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display max_width 400px
  # A picture with its name on a bar over its foot; the name's link covers the figure.
  #
  # - Level: Molecule
  # - Kind: Cards
  # - Used in: app/components/speaker_item_component.html.erb, app/components/game_component.html.erb
  class FigureComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A named picture with a line under its bar, all of it one link.
    # @param size select {{ DesignSystem.registry.values(:figure, :size) }}
    def default(size: :sm)
      figure(size:, href: "#")
    end

    # Without an address the name is plain text.
    def without_link
      figure
    end

    private

    def figure(**)
      render(FigureComponent.new(name: "範例名稱", level: 3, **)) do |figure|
        figure.with_image(record: with_image(Speaker.new, :avatar), field: :avatar, variant: :v1)
        "圖片下方的說明"
      end
    end
  end
end
