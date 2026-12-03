# frozen_string_literal: true

module Ui
  # A heading on Tailwind's type scale; the caller places it.
  class HeadingComponent < ViewComponent::Base
    SIZES = {
      "4xl" => "text-4xl antialiased",
      "3xl" => "text-3xl",
      "2xl" => "text-2xl",
      "xl" => "text-xl",
      "lg" => "text-lg"
    }.freeze
    TONES = { default: nil, primary: "text-primary" }.freeze
    WEIGHTS = { semibold: "font-semibold", bold: "font-bold" }.freeze

    def initialize(level: 1, size: "3xl", tone: :default, weight: :semibold, **html)
      super()
      @level = level
      @size = size.to_s
      @tone = tone
      @weight = weight
      @html = html
    end

    def call
      content_tag(:"h#{@level}", content, **@html,
                  class: class_names(WEIGHTS.fetch(@weight), SIZES.fetch(@size), TONES.fetch(@tone), @html[:class]))
    end
  end
end
