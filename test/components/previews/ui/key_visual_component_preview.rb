# frozen_string_literal: true

require_relative "../preview_images"

module Ui
  # @logical_path atoms
  # The year's key visual behind a bright band, both slanted by their frame's height. A year without a
  # slide shows hatching, or one flat colour where the visual is `full`.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: app/components/hero_component.html.erb, app/components/footer_component.html.erb,
  #   app/components/navigation_component.html.erb
  class KeyVisualComponentPreview < ViewComponent::Preview
    include PreviewImages

    # The picture hanging from the top edge, as in a Hero, standing on the bottom one, as in the Footer,
    # or running between both, as behind the open menu.
    # @param edge select {{ DesignSystem.registry.values(:key_visual, :edge) }}
    # @param filled toggle
    def default(edge: :top, filled: true)
      slide = with_image(Slider.new, :image) if ActiveModel::Type::Boolean.new.cast(filled)
      render_with_template(locals: { slide:, edge: edge.to_sym })
    end
  end
end
