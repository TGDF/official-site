# frozen_string_literal: true

module Ui
  # A button or a link that looks like one. With `method:` it submits through `button_to`.
  # Its look is the registry's `button` (config/design_system.json), three independent axes:
  # how prominent it is (`variant:`), its colour (`tone:`) and its box (`size:`). A primary
  # button has the theme's cut corners. On a strip the inverse tone scope turns it to the secondary
  # colour, so it needs no variant of its own.
  class ButtonComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :primary, tone: :default, size: :md, href: nil, method: nil, confirm: nil, icon: nil, type: "button", **html)
      super()
      @variant = variant
      @tone = tone
      @size = size
      @href = href
      @method = method
      @confirm = confirm
      @icon = icon
      @type = type
      @html = html
    end

    def call
      if @href && @method
        helpers.button_to(@href, method: @method, form_class: look(:button, :form), **attributes(data: confirm_data)) { label }
      elsif @href
        link_to(@href, **attributes) { label }
      else
        tag.button(label, type: @type, **attributes)
      end
    end

    private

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
