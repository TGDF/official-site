# frozen_string_literal: true

module Ui
  # A button or a link that looks like one. With `method:` it submits through `button_to`.
  # Its look is three independent axes: colour by meaning (`variant:`), height and padding
  # (`size:`) and corners (`shape:`).
  class ButtonComponent < ViewComponent::Base
    BASE = "inline-flex items-center justify-center gap-2 whitespace-nowrap cursor-pointer " \
           "transition-colors duration-base ease-base #{States::FOCUS} #{States::DISABLED}".freeze
    VARIANTS = {
      primary: "bg-primary text-primary-foreground hover:bg-primary-hover",
      outline: "border border-input text-muted-foreground #{States::HOVER}",
      ghost: "text-muted-foreground #{States::HOVER}",
      destructive: "bg-destructive text-destructive-foreground hover:bg-destructive-hover",
      ghost_destructive: "text-destructive hover:bg-destructive-muted",
      # On a filled surface, such as the primary band, the button fills with that surface's foreground.
      inverse: "bg-primary-foreground text-primary"
    }.freeze
    SIZES = {
      sm: "h-8 px-3 text-label",
      md: "h-9 px-4 text-label",
      lg: "h-10 px-4 text-label",
      # The prominent call to action reads at body size, as the front's did.
      xl: "h-12 px-8 text-body font-medium"
    }.freeze
    SHAPES = { control: "rounded-control", full: "rounded-full" }.freeze

    # Alias for callers not yet moved.
    SIZE_ALIASES = { block: :lg, inline: :md }.freeze
    # Alias for callers not yet moved.
    SHAPE_ALIASES = { rounded: :control, pill: :full, square: :control }.freeze
    # Alias for callers not yet moved: `size: :block` also spans its container.
    BLOCK = "w-full"

    def initialize(variant: :primary, size: :md, shape: :control, href: nil, method: nil, confirm: nil, icon: nil, type: "button", **html)
      super()
      @variant = variant
      @block = size == :block
      @size = SIZE_ALIASES.fetch(size, size)
      @shape = SHAPE_ALIASES.fetch(shape, shape)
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
      @html.merge(class: class_names(BASE, VARIANTS.fetch(@variant), SIZES.fetch(@size), SHAPES.fetch(@shape),
                                     (BLOCK if @block), @html[:class]),
                  data: data.merge(@html.fetch(:data, {})))
    end

    def confirm_data
      @confirm ? { turbo_confirm: @confirm } : {}
    end
  end
end
