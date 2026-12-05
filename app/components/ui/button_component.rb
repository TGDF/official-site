# frozen_string_literal: true

module Ui
  # A button or a link that looks like one. With `method:` it submits through `button_to`.
  # Its look is three independent axes: colour (`variant:`), box and type (`size:`) and corners (`shape:`).
  class ButtonComponent < ViewComponent::Base
    BASE = "items-center justify-center gap-1 cursor-pointer #{States::FOCUS} #{States::DISABLED}".freeze
    VARIANTS = {
      primary: "bg-primary text-primary-foreground hover:bg-primary-hover",
      outline: "border border-input text-muted-foreground hover:bg-accent",
      ghost: "text-muted-foreground hover:bg-accent hover:text-accent-foreground",
      destructive: "bg-destructive text-destructive-foreground hover:bg-destructive-hover",
      ghost_destructive: "text-destructive hover:bg-destructive-muted",
      inverse: "bg-primary-foreground text-primary"
    }.freeze
    # Fixed-height sizes keep their label on one line; `inline` and `lg` take the surrounding type.
    SIZES = {
      sm: "inline-flex h-8 whitespace-nowrap px-3 text-sm font-medium",
      md: "inline-flex h-9 whitespace-nowrap px-4 text-sm font-medium",
      block: "flex h-10 w-full whitespace-nowrap px-4 text-sm font-medium",
      inline: "inline px-4 py-2",
      lg: "inline-block px-8 py-3"
    }.freeze
    SHAPES = { rounded: "rounded-md", pill: "rounded-full", square: nil }.freeze

    def initialize(variant: :primary, size: :md, shape: :rounded, href: nil, method: nil, confirm: nil, icon: nil, type: "button", **html)
      super()
      @variant = variant
      @size = size
      @shape = shape
      @href = href
      @method = method
      @confirm = confirm
      @icon = icon
      @type = type
      @html = html
    end

    def call
      if @href && @method
        helpers.button_to(@href, method: @method, form_class: "inline-block", **attributes(data: confirm_data)) { label }
      elsif @href
        link_to(@href, **attributes) { label }
      else
        tag.button(label, type: @type, **attributes)
      end
    end

    private

    def label
      return content unless @icon

      safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(content) ])
    end

    def attributes(data: {})
      @html.merge(class: class_names(BASE, VARIANTS.fetch(@variant), SIZES.fetch(@size), SHAPES.fetch(@shape), @html[:class]),
                  data: data.merge(@html.fetch(:data, {})))
    end

    def confirm_data
      @confirm ? { turbo_confirm: @confirm } : {}
    end
  end
end
