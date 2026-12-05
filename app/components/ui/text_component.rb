# frozen_string_literal: true

module Ui
  # A run of text at a type role and a tone other than the page's own, such as a muted caption.
  # Without a role it takes its container's, as inside a heading.
  class TextComponent < ViewComponent::Base
    ROLES = { none: nil, body: "text-body", label: "text-label", caption: "text-caption" }.freeze
    TONES = { default: nil, muted: "text-muted-foreground", primary: "text-primary", destructive: "text-destructive" }.freeze
    WEIGHTS = { normal: nil, medium: "font-medium", semibold: "font-semibold" }.freeze

    # Alias for callers not yet moved.
    # Small print is a caption, the sidebar's site name a label, and the agenda day's date takes its
    # heading's role.
    SIZE_ROLES = { base: :none, xs: :caption, sm: :caption, lg: :label, xl: :none }.freeze
    # Alias for callers not yet moved.
    TONE_ALIASES = { subtle: :muted }.freeze

    def initialize(tone: :muted, role: nil, weight: :normal, tag: :span, size: :base, **html)
      super()
      @tone = TONE_ALIASES.fetch(tone, tone)
      @role = role || SIZE_ROLES.fetch(size.to_sym)
      @weight = weight
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: class_names(ROLES.fetch(@role), WEIGHTS.fetch(@weight), TONES.fetch(@tone), @html[:class]))
    end
  end
end
