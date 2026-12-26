# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display max_width 640px
  # One record on a quiet surface, with its label or its picture hung off the top corner.
  #
  # - Level: Molecule
  # - Kind: Cards
  # - Used in: app/components/news_item_component.html.erb, app/components/news_article_component.html.erb,
  #   app/components/session_item_component.html.erb, app/components/partner_item_component.html.erb,
  #   app/components/agenda/slot_component.html.erb
  class ItemComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A labelled record, all of it one link.
    def default
      render_with_template
    end

    # A picture beside the title and a description under both, whose link opens its own page.
    # @param wide toggle
    def with_picture(wide: false)
      render_with_template(locals: { wide:, partner: with_image(Sponsor.new, :logo) })
    end

    # Over the foot of the picture before it, which the title's link covers too.
    # @param overlap toggle
    def over_a_picture(overlap: true)
      render_with_template(locals: { overlap:, news: with_image(News.new, :thumbnail) })
    end
  end
end
