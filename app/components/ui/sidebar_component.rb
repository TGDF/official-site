# frozen_string_literal: true

module Ui
  # The admin's navigation: a header, the navigation as content, and a footer line of caption text
  # behind an icon, such as the running version, on a flat Surface ruled
  # off from the page by a vertical Separator. It is the panel of a ui-sdk Collapsible. Below lg it
  # opens over the page, under the top bar, from a toggle Button there; from lg it stays beside the
  # page, which the sidebar controller keeps open. `open` renders it opened below lg, as the
  # toggle shows it. The registry's `sidebar` places its parts.
  class SidebarComponent < ViewComponent::Base
    include LooksHelper

    # The footer's line: the icon, then the text given as content.
    class FooterComponent < ViewComponent::Base
      include LooksHelper

      def initialize(icon:)
        super()
        @icon = icon
      end

      def call
        render(Ui::TextComponent.new(tag: :div, role: :caption, class: look(:sidebar, :footer_item))) do
          safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(content) ])
        end
      end
    end

    renders_one :header
    renders_one :footer, FooterComponent

    def initialize(open: false)
      super()
      @open = open
    end
  end
end
