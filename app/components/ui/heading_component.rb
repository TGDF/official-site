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

    # Alias for callers not yet moved.
    # `size:` 4xl, the front's section title, is the display role, and any other size takes the
    # level's role; `weight:` is dropped, as the role sets the weight.
    def initialize(level:, role: nil, tone: :default, visibility: :visible, size: nil, weight: nil, **html)
      super()
      @level = level
      @role = role || (:display if size.to_s == "4xl") || (level == 1 ? :headline : :title)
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
