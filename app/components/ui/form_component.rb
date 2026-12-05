# frozen_string_literal: true

module Ui
  # The form of one record: its errors, its body of fields and its actions, one rhythm apart
  # (docs/design-system.md#forms). It takes `form_with`'s options and yields a Ui::FormBuilder,
  # whose `errors`, `body` and `actions` render the parts:
  #
  #   render Ui::FormComponent.new(model: [:admin, tag]) do |f|
  #     f.errors + f.body { f.field(:name) { f.text_field :name } } + f.actions { f.submit }
  #   end
  class FormComponent < ViewComponent::Base
    # The fields of a form, one rhythm apart. Wider screens may set them in columns; a field
    # that spans them is placed by the form.
    class BodyComponent < ViewComponent::Base
      BASE = "grid grid-cols-1 gap-x-6 gap-y-4"
      COLUMNS = { 1 => nil, 2 => "md:grid-cols-2", 3 => "md:grid-cols-2 lg:grid-cols-3" }.freeze

      def initialize(columns: 1)
        super()
        @columns = columns
      end

      def call
        tag.div(content, class: class_names(BASE, COLUMNS.fetch(@columns)))
      end
    end

    # The submit and cancel buttons at the end of a form, under a rule; they wrap on a narrow screen.
    class ActionsComponent < ViewComponent::Base
      def call
        tag.footer(class: "flex flex-col gap-4") do
          render(Ui::SeparatorComponent.new) + tag.div(content, class: "flex flex-wrap justify-end gap-3")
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
      view_context.form_with(**@options, builder: Ui::FormBuilder, html: html.merge(class: class_names("flex flex-col gap-6", html[:class]))) do |builder|
        view_context.capture(builder, &@form)
      end
    end
  end
end
