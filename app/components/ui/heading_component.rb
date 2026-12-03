# frozen_string_literal: true

module Ui
  # A heading on Tailwind's type scale; the caller places it and names its level in the page
  # outline. A visually hidden heading gives a page with no visible title its place in the outline.
  class HeadingComponent < ViewComponent::Base
    SIZES = {
      "4xl" => "text-4xl",
      "3xl" => "text-3xl",
      "2xl" => "text-2xl",
      "xl" => "text-xl",
      "lg" => "text-lg",
      "base" => "text-base"
    }.freeze
    TONES = { default: nil, primary: "text-primary" }.freeze
    WEIGHTS = { semibold: "font-semibold", bold: "font-bold" }.freeze
    VISIBILITIES = { visible: nil, visually_hidden: "sr-only" }.freeze

    def initialize(level:, size: "3xl", tone: :default, weight: :semibold, visibility: :visible, **html)
      super()
      @level = level
      @size = size.to_s
      @tone = tone
      @weight = weight
      @visibility = visibility
      @html = html
    end

    def call
      content_tag(:"h#{@level}", content, **@html,
                  class: class_names(WEIGHTS.fetch(@weight), SIZES.fetch(@size), TONES.fetch(@tone),
                                     VISIBILITIES.fetch(@visibility), @html[:class]))
    end
  end
end
