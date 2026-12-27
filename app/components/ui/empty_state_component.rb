# frozen_string_literal: true

module Ui
  # What a place shows with nothing in it: a sentence saying so, a `description:` of what comes next and,
  # where the person may add the first entry, the button that adds it. Its surface is `data-empty`, and
  # `variant:` is the ground it rests on: the admin's outline is dashed as a place to add to, and the front
  # takes the ground of what will fill it. The caller gives the sentence as content and the button through
  # `with_action`.
  class EmptyStateComponent < ViewComponent::Base
    include LooksHelper

    renders_one :action, Ui::ButtonComponent

    def initialize(description: nil, variant: :outline, **html)
      super()
      @description = description
      @variant = variant
      @html = html
    end

    def call
      render(Ui::SurfaceComponent.new(variant: @variant, **@html, data: { page_transition_target: "part", **@html.fetch(:data, {}), empty: "" },
                                  class: look(:empty_state, :ground, class: @html[:class]))) do
        tag.div(class: look(:empty_state)) do
          safe_join([ render(Ui::TextComponent.new(size: :"heading-md", tone: :inherit, tag: :p)) { content }, description, action ].compact)
        end
      end
    end

    private

    def description = (render(Ui::TextComponent.new(size: :sm, tag: :p)) { @description } if @description)
  end
end
