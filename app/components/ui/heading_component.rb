# frozen_string_literal: true

module Ui
  # A heading at a type role; the caller places it and names its level in the page outline. The
  # role sets its size, line height and weight. Without one, an h1 is the page's title (headline)
  # and any other level titles a section or a card (title). A visually hidden heading gives a page
  # with no visible title its place in the outline.
  class HeadingComponent < ViewComponent::Base
    ROLES = { display: "text-display", headline: "text-headline", title: "text-title" }.freeze
    TONES = { default: nil, primary: "text-primary" }.freeze
    VISIBILITIES = { visible: nil, visually_hidden: "sr-only" }.freeze

    def initialize(level:, role: nil, tone: :default, visibility: :visible, **html)
      super()
      @level = level
      @role = role || (level == 1 ? :headline : :title)
      @tone = tone
      @visibility = visibility
      @html = html
    end

    def call
      content_tag(:"h#{@level}", content, **@html,
                  class: class_names(ROLES.fetch(@role), TONES.fetch(@tone), VISIBILITIES.fetch(@visibility), @html[:class]))
    end
  end
end
