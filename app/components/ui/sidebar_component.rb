# frozen_string_literal: true

module Ui
  # The fixed admin sidebar: a header, the navigation as content, and a footer.
  class SidebarComponent < ViewComponent::Base
    renders_one :header
    renders_one :footer
  end
end
