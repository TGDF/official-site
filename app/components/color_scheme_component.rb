# frozen_string_literal: true

# ColorScheme: the button that turns the front's colours from the system's to light, to dark and back. It holds a
# label for each and shows the one in effect, by the `data-color-scheme` on <html>, so it is right before any script
# runs. `labelled:` writes the name out beside the icon; otherwise only assistive technology reads it.
class ColorSchemeComponent < ViewComponent::Base
  include LooksHelper

  ICONS = { auto: "sun-moon", light: "sun", dark: "moon" }.freeze

  def initialize(labelled: false, size: :md)
    super()
    @labelled = labelled
    @size = size
  end

  def call
    render(Ui::ButtonComponent.new(variant: :ghost, size: @size, data: { action: "color-scheme#next" })) do
      safe_join(ICONS.map { |scheme, icon| label(scheme, icon) })
    end
  end

  private

  def label(scheme, icon)
    tag.span(class: look(:color_scheme, scheme:)) do
      render(Ui::IconComponent.new(name: icon)) + tag.span(t(".#{scheme}"), class: ("sr-only" unless @labelled))
    end
  end
end
