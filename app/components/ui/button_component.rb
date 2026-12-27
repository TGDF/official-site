# frozen_string_literal: true

module Ui
  # A button or a link that looks like one. With `method:` it submits through `button_to`.
  # Its look is the registry's `button` (config/design_system.json), three independent axes:
  # how prominent it is (`variant:`), its colour (`tone:`) and its box (`size:`). A primary
  # button has the theme's cut corners. On a strip the inverse tone scope turns it to the secondary
  # colour, so it needs no variant of its own. `floating:` sets it on a plate of the page's ground, whose
  # edge keeps it apart from whatever scrolls beneath it. A primary one is bright while what it leads to is
  # in effect, by its `data-active`.
  class ButtonComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :primary, tone: :default, size: :md, href: nil, method: nil, confirm: nil, icon: nil, floating: false, type: "button", **html)
      super()
      @variant = variant
      @tone = tone
      @size = size
      @href = href
      @method = method
      @confirm = confirm
      @icon = icon
      @floating = floating
      @type = type
      @html = html
    end

    def call
      @floating ? tag.span(button, class: look(:button, :plate)) : button
    end

    private

    def button
      if @href && @method
        helpers.button_to(@href, method: @method, form_class: look(:button, :form), **attributes(data: confirm_data)) { label }
      elsif @href
        link_to(@href, **attributes) { label }
      else
        tag.button(label, type: @type, **attributes)
      end
    end

    def label
      return content unless @icon

      safe_join([ render(Ui::IconComponent.new(name: @icon)), (tag.span(content) if content?) ].compact)
    end

    def attributes(data: {})
      @html.merge(class: look(:button, variant: @variant, tone: @tone, size: @size, class: @html[:class]),
                  data: data.merge(@html.fetch(:data, {})))
    end

    def confirm_data
      @confirm ? { turbo_confirm: @confirm } : {}
    end
  end
end
