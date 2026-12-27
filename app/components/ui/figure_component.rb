# frozen_string_literal: true

module Ui
  # A picture with its name on a bar over its foot, as an HTML figure has its caption. With an `href:` the
  # name's link covers the figure, its content under the bar included, and turns the bar bright under the
  # pointer. What has links of its own stays outside the figure.
  class FigureComponent < ViewComponent::Base
    include LooksHelper

    renders_one :image, ->(**options) { ImageComponent.new(width: :full, cut: :md, **options) }

    # `link:` are the link's own attributes, such as its `target`.
    def initialize(name:, level:, href: nil, link: {}, size: :sm, tag: :div, **html)
      super()
      @name = name
      @level = level
      @href = href
      @link = link
      @size = size
      @tag = tag
      @html = html
    end

    private

    # A figure that opens a record moves on to its page (docs/design-system.md#page-transitions).
    def transition(part) = ({ page_transition_target: part, record: @href } if @href)

    def title
      return @name if @href.blank?

      render(LinkComponent.new(href: @href, underline: :none, tone: :monochrome, stretched: true, **@link, class: look(:figure, :link))) { @name }
    end
  end
end
