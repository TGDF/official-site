# frozen_string_literal: true

module Ui
  # One tab of a Tabs: a link to another view of the same page, for a ui-sdk Tabs tab to wrap.
  # The selected tab is marked by a two-pixel rule from data-selected, which ui-sdk keeps on the
  # selected tab's link; `selected:` writes it on the server so the mark shows before the upgrade.
  class TabComponent < ViewComponent::Base
    BASE = "-mb-px inline-flex items-center whitespace-nowrap border-b-2 border-transparent px-3 py-2 " \
           "text-label text-muted-foreground hover:text-foreground " \
           "data-selected:border-primary data-selected:text-foreground #{States::FOCUS}".freeze

    def initialize(href:, selected: false, **html)
      super()
      @href = href
      @selected = selected
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: class_names(BASE, @html[:class]),
                                       data: { selected: @selected || nil, **@html.fetch(:data, {}) })
    end
  end
end
