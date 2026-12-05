# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # Rich text from the editor, set with the typography plugin.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/block_component.html.erb`, `app/components/news_article_component.html.erb`, `app/components/news_list_item_component.html.erb`, `app/views/indie_spaces/index.html.erb`, and 2 more
  class ProseComponentPreview < ViewComponent::Preview
    # Full-width rich text on the page; the inverse tone sits on the primary band.
    # @param width select {{ Ui::ProseComponent::WIDTHS.keys }}
    # @param tone select {{ Ui::ProseComponent::TONES.keys }}
    def default(width: :full, tone: :default)
      render_with_template(locals: { width: width.to_sym, tone: tone.to_sym })
    end

    # A session description at reading width on the primary band, as on a speaker's page.
    def inverse
      render_with_template(template: "ui/prose_component_preview/default", locals: { width: :readable, tone: :inverse })
    end

    # The same rich text in the admin theme, which a shared atom renders in as well.
    # @display theme admin
    # @param width select {{ Ui::ProseComponent::WIDTHS.keys }}
    def admin(width: :full)
      render_with_template(template: "ui/prose_component_preview/default", locals: { width: width.to_sym, tone: :default })
    end
  end
end
