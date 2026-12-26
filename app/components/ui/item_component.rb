# frozen_string_literal: true

module Ui
  # One record on a quiet surface: its label on a ribbon hung off the top corner, or its picture there, then
  # its content, and a description across its foot. A `title` with an `href:` opens the record from anywhere on
  # the item, and a link in the description stays above it. `overlap:` lays the item over the foot of a picture
  # before it; its title then covers the nearest `relative` ancestor, the picture included. A `wide` one sets
  # its picture beside its text from lg.
  class ItemComponent < ViewComponent::Base
    include LooksHelper

    renders_one :label, ->(tag: :p, **html) { RibbonComponent.new(tag:, **html, class: look(:item, :label)) }
    renders_one :media, ->(**html, &block) { tag.div(**html, class: part(:media, class: html[:class]), &block) }
    renders_one :description, -> { ProseComponent.new(class: part(:description)) }

    def initialize(tag: :article, overlap: false, wide: false, **html)
      super()
      @tag = tag
      @axes = { overlap:, wide: }
      @html = html
    end

    # The record's name as a heading, for the item's content; `link` are its link's own attributes.
    def title(name, level:, size: :sm, tone: :inherit, href: nil, class: nil, **link)
      render(HeadingComponent.new(level:, size:, tone:, class: binding.local_variable_get(:class))) do
        next name if href.blank?

        render(LinkComponent.new(href:, underline: :none, tone: :inherit, stretched: true, **link, class: part(:link))) { name }
      end
    end

    private

    def part(slot = :root, **) = look(:item, slot, **@axes, **)
  end
end
