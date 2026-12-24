# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme front
  #
  # Rich text from the editor, set with the typography plugin.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/block_component.html.erb`, `app/components/news_article_component.html.erb`, `app/components/news_item_component.html.erb`, `app/views/indie_spaces/index.html.erb`, and 7 more
  class ProseComponentPreview < ViewComponent::Preview
    # Full-width rich text on the page.
    # @param width select {{ DesignSystem.registry.values(:prose, :width) }}
    def default(width: :full)
      render_with_template(locals: { width: width.to_sym, on_strip: false })
    end

    # A session description at reading width on the primary strip, as on a speaker's page; the strip's
    # inverse scope sets its colours.
    def on_strip
      render_with_template(template: "ui/prose_component_preview/default", locals: { width: :readable, on_strip: true })
    end
  end
end
