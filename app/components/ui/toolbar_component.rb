# frozen_string_literal: true

module Ui
  # Controls acting on one view, such as the agenda editor's: the ui-sdk Toolbar, which gives them
  # one tab stop and moves between them with the arrow keys. Each control is a Button, as a button
  # or as a link.
  class ToolbarComponent < ViewComponent::Base
    include LooksHelper

    renders_many :items, types: {
      button: lambda { |**button, &block| tag.ui_toolbar_button { render(Ui::ButtonComponent.new(**button), &block) } },
      link: lambda { |href:, **button, &block| tag.ui_toolbar_link { render(Ui::ButtonComponent.new(href:, **button), &block) } }
    }

    def initialize(label:)
      super()
      @label = label
    end

    def call
      tag.ui_toolbar(safe_join(items), class: look(:row, gap: :related, align: :center, wrap: true), aria: { label: @label })
    end
  end
end
