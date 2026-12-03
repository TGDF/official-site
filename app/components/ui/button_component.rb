# frozen_string_literal: true

module Ui
  # A button or a link that looks like one. With `method:` it submits through `button_to`.
  class ButtonComponent < ViewComponent::Base
    CONTROL = "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:pointer-events-none disabled:opacity-50"
    VARIANTS = {
      primary: "flex h-9 items-center justify-center rounded-md bg-primary px-4 text-sm text-primary-foreground hover:bg-primary-hover #{CONTROL}",
      block: "h-10 w-full cursor-pointer rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground hover:bg-primary-hover #{CONTROL}",
      outline: "rounded-md border border-input px-4 py-2 text-sm font-medium text-muted-foreground hover:bg-accent #{CONTROL}",
      ghost: "flex items-center rounded-md px-3 py-1.5 text-sm text-muted-foreground hover:bg-muted #{CONTROL}",
      ghost_destructive: "flex items-center rounded-md px-3 py-1.5 text-sm text-destructive hover:bg-destructive-muted #{CONTROL}",
      solid: "bg-primary px-4 py-2 text-primary-foreground hover:bg-primary-hover",
      pill: "inline-block rounded-full bg-primary-foreground px-8 py-3 text-primary"
    }.freeze

    def initialize(variant: :primary, href: nil, method: nil, confirm: nil, icon: nil, type: "button", **html)
      super()
      @variant = variant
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

      safe_join([ tag.i(class: "fa fa-#{@icon} mr-1 h-4 w-4", aria: { hidden: true }), tag.span(content) ])
    end

    def attributes(data: {})
      @html.merge(class: class_names(VARIANTS.fetch(@variant), @html[:class]), data: data.merge(@html.fetch(:data, {})))
    end

    def confirm_data
      @confirm ? { turbo_confirm: @confirm } : {}
    end
  end
end
