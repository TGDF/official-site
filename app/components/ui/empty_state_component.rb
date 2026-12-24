# frozen_string_literal: true

module Ui
  # What a list shows with nothing in it: a sentence saying so and, where the person may add the first
  # entry, the button that adds it. It is a place with nothing in it yet, so its surface is `data-empty`.
  # The caller gives the sentence as content and the button through `with_action`.
  class EmptyStateComponent < ViewComponent::Base
    include LooksHelper

    renders_one :action, Ui::ButtonComponent

    def initialize(**html)
      super()
      @html = html
    end

    def call
      render(Ui::SurfaceComponent.new(variant: :outline, **@html, data: { **@html.fetch(:data, {}), empty: "" })) do
        tag.div(class: look(:empty_state)) do
          safe_join([ render(Ui::TextComponent.new(role: :body, tag: :p)) { content }, action ].compact)
        end
      end
    end
  end
end
