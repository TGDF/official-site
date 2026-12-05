# frozen_string_literal: true

module Ui
  # A run of text at a type role and a tone other than the page's own, such as a muted caption, a
  # form field's label (`role: :label, tone: :inherit`) or its hint (`role: :caption`). Without a
  # role it takes its container's, as inside a heading.
  class TextComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tone: :muted, role: :none, weight: :normal, align: :inherit, flow: :normal, tag: :span, **html)
      super()
      @axes = { tone:, role:, weight:, align:, flow: }
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: look(:text, **@axes, class: @html[:class]))
    end
  end
end
