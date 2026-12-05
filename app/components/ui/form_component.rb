# frozen_string_literal: true

module Ui
  # The form of one record: its errors, its body of fields and its actions, one rhythm apart
  # (docs/design-system.md#forms). It takes `form_with`'s options and yields a Ui::FormBuilder,
  # whose `errors`, `body` and `actions` render the parts, and `section` groups a long form's fields:
  #
  #   render Ui::FormComponent.new(model: [:admin, tag]) do |f|
  #     f.errors + f.body { f.field(:name) { f.text_field :name } } + f.actions { f.submit }
  #   end
  class FormComponent < ViewComponent::Base
    include LooksHelper

    # The fields of a form, one rhythm apart. Wider screens may set them in columns; a field
    # that spans them is placed by the form.
    class BodyComponent < ViewComponent::Base
      include LooksHelper

      COLUMNS = { 1 => "grid-cols-1", 2 => "grid-cols-1 md:grid-cols-2", 3 => "grid-cols-1 md:grid-cols-2 lg:grid-cols-3" }.freeze

      def initialize(columns: 1)
        super()
        @columns = columns
      end

      def call
        tag.div(content, class: look(:form, :body, class: COLUMNS.fetch(@columns)))
      end
    end

    # The submit and cancel buttons at the end of a form, under a rule; they wrap on a narrow screen.
    class ActionsComponent < ViewComponent::Base
      include LooksHelper

      def call
        tag.footer(class: look(:stack, gap: :part)) do
          render(Ui::SeparatorComponent.new) + tag.div(content, class: look(:row, gap: :snug, wrap: true, justify: :end))
        end
      end
    end

    # One group of a long form's fields under its title and description, ending in its own submit;
    # every submit saves the whole form.
    class SectionComponent < ViewComponent::Base
      include LooksHelper

      def initialize(title:, description:)
        super()
        @title = title
        @description = description
      end

      def call
        tag.section(class: look(:stack, gap: :cluster)) do
          safe_join([ tag.div(class: look(:stack, gap: :related)) do
                        render(Ui::HeadingComponent.new(level: 2, role: :title)) { @title } +
                          render(Ui::TextComponent.new(role: :body, tag: :p)) { @description }
                      end,
                      content ])
        end
      end
    end

    def initialize(**options)
      super()
      @options = options
    end

    # The block fills the form through the builder, so it is kept for `form_with` rather than
    # captured as the component's content.
    def render_in(view_context, **, &form)
      @form = form
      super(view_context, **, &nil)
    end

    # The page's view builds the form, so the builder reaches every view helper its controls call,
    # such as Action Text's editor tag.
    def call
      html = @options.fetch(:html, {})
      view_context.form_with(**@options, builder: Ui::FormBuilder, html: html.merge(class: look(:stack, gap: :cluster, class: html[:class]))) do |builder|
        view_context.capture(builder, &@form)
      end
    end
  end
end
