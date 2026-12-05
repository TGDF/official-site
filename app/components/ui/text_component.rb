# frozen_string_literal: true

module Ui
  # A run of text at a type role and a tone other than the page's own, such as a muted caption.
  # Without a role it takes its container's, as inside a heading.
  class TextComponent < ViewComponent::Base
    ROLES = { none: nil, body: "text-body", label: "text-label", caption: "text-caption" }.freeze
    TONES = { default: nil, muted: "text-muted-foreground", primary: "text-primary", destructive: "text-destructive" }.freeze
    WEIGHTS = { normal: nil, medium: "font-medium", semibold: "font-semibold" }.freeze

    def initialize(tone: :muted, role: :none, weight: :normal, tag: :span, **html)
      super()
      @tone = tone
      @role = role
      @weight = weight
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: class_names(ROLES.fetch(@role), WEIGHTS.fetch(@weight), TONES.fetch(@tone), @html[:class]))
    end
  end
end
