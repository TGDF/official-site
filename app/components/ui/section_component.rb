# frozen_string_literal: true

module Ui
  # A titled section of a front page: a SectionHeader at the given outline level, above its content. A
  # section led by a figure, as the home page's about, shows the figure to the page's end edge, and its title
  # and content on a quiet panel over it. `layout: :split` sets a section of a page to read, such as the code
  # of conduct, with its title beside its text from lg; one without a title keeps the text's column.
  class SectionComponent < ViewComponent::Base
    include LooksHelper

    renders_one :figure

    def initialize(title: nil, level: 2, layout: :stacked, **html)
      super()
      @title = title
      @level = level
      @layout = layout
      @html = html
    end

    def call
      # The content runs first, as it is where a caller fills the figure.
      text = content
      return split(text) if @layout == :split

      tag.section(**@html.except(:class), class: look(:section, class: @html[:class])) { figure? ? lead(text) : header + text }
    end

    private

    def split(text)
      tag.section(**@html.except(:class), class: look(:section, :split, class: @html[:class])) do
        safe_join([ (render(Ui::SectionHeaderComponent.new(title: @title, level: @level, rule: :narrow)) if @title),
                    tag.div(text, class: look(:section, :text), data: { page_transition_target: "part" }) ].compact)
      end
    end

    def header = tag.div(render(Ui::SectionHeaderComponent.new(title: @title, level: @level)), class: look(:section, :heading_row))

    def lead(text)
      tag.div(class: look(:section, :lead)) do
        tag.div(picture, class: look(:section, :figure)) + tag.div(panel(text), class: look(:section, :body))
      end
    end

    def picture = render(Ui::SurfaceComponent.new(variant: :accent, class: look(:section, :accent))) + tag.div(figure, class: "relative")

    def panel(text)
      render(Ui::SurfaceComponent.new(variant: :muted, class: look(:section, :panel))) do
        render(Ui::HeadingComponent.new(level: @level, size: :md, class: look(:section, :title))) { render(Ui::RibbonComponent.new(size: :lg)) { @title } } +
          tag.div(text, class: look(:section, :prose))
      end
    end
  end
end
