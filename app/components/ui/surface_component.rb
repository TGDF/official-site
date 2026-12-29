# frozen_string_literal: true

module Ui
  # The bare ground a part sits on: its fill, edge and padding, never what it holds
  # (docs/design-system.md#surfaces). An outline surface is a panel of the page's ground with an edge, and a muted one a
  # quiet ground whose corner the front marks. An offset one lies on a plate shifted by 16px, which its
  # parent leaves room for, and an `offset_accent` one on the year's bright colour. A status one is tinted
  # by the status its `data-tone` names. A brand one is the year's dark colour on a bright plate, an
  # inverse tone scope. An outline one with nothing in it yet is `data-empty`, dashed as a place to add to. What a
  # person may do with a part belongs to the feature that offers it, as in the registry's
  # `agenda_editor`. What floats over the page, such as a menu or a dialog, is its `overlay`.
  #
  # It never clips: content wider than it breaks its words or scrolls inside its own part, such as a table.
  class SurfaceComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :outline, padding: :none, tag: :div, **html)
      super()
      @axes = { variant:, padding: }
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, **tone, class: look(:surface, **@axes, class: @html[:class]))
    end

    private

    def tone = @axes[:variant] == :brand ? { data: { tone: "inverse", **@html.fetch(:data, {}) } } : {}
  end
end
