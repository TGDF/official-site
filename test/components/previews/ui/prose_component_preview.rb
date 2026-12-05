# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # Rich text from the editor, set with the typography plugin.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/block_component.html.erb`, `app/components/news_article_component.html.erb`, `app/components/news_item_component.html.erb`, `app/views/indie_spaces/index.html.erb`, and 7 more
  class ProseComponentPreview < ViewComponent::Preview
    # Full-width rich text on the page.
    # @param width select {{ %i[readable full] }}
    def default(width: :full)
      render_with_template(locals: { width: width.to_sym, on_band: false })
    end

    # A session description at reading width on the primary band, as on a speaker's page; the band's
    # inverse scope sets its colours.
    def on_band
      render_with_template(template: "ui/prose_component_preview/default", locals: { width: :readable, on_band: true })
    end

    # The same rich text in the admin theme, which a shared atom renders in as well.
    # @display theme admin
    # @param width select {{ %i[readable full] }}
    def admin(width: :full)
      render_with_template(template: "ui/prose_component_preview/default", locals: { width: width.to_sym, on_band: false })
    end
  end
end
