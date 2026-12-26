# frozen_string_literal: true

require_relative "../preview_images"

module Ui
  # @logical_path atoms
  # An attached image drawn at the size of the variant it serves. Its box comes from the
  # variant, so no container stretches it; a narrower container scales it down. Full width
  # is for banners that span their container.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: speaker cards and page (`speaker_item_component`, `speakers/show`), partner logos
  #   and cards, game cards, news thumbnails, the navigation logo, slider and about banners
  #   (`width: :full`), `Ui::ImageFieldComponent`, and the sliders table (`admin/sliders/_slider`)
  class ImageComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A speaker avatar at the 384px variant; full width stretches it across its frame, and a cut takes
    # its corner off on the front. The inverse tone draws a logo white.
    # @param width select {{ DesignSystem.registry.values(:image, :width) }}
    # @param cut select {{ DesignSystem.registry.values(:image, :cut) }}
    # @param tone select {{ DesignSystem.registry.values(:image, :tone) }}
    def default(width: :auto, cut: :none, tone: :default)
      render(Ui::ImageComponent.new(record: with_image(Speaker.new, :avatar), field: :avatar, variant: :v1, width: width.to_sym, cut: cut.to_sym, tone: tone.to_sym))
    end

    # A record still without its picture: the box it will take, hatched, at the site figure's 16:9.
    # @param cut select {{ DesignSystem.registry.values(:image, :cut) }}
    def empty(cut: :lg)
      render(Ui::ImageComponent.new(record: Site.new, field: :figure, variant: :default, width: :full, cut: cut.to_sym))
    end
  end
end
