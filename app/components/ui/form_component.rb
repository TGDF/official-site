# frozen_string_literal: true

module Ui
  # The form of one record: its errors, its body of fields and its actions, one rhythm apart
  # (docs/design-system.md#forms). It takes `form_with`'s options and yields a Ui::FormBuilder,
  # whose `errors`, `body` and `actions` render the parts. A page sets its fields on `panels`, and `section`
  # groups a long form's fields:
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

    # The fields of a page's form on Surfaces: what the record is about, given as content, and beside it
    # from lg what an administrator sets once, such as its picture or its order, in one `aside` each.
    class PanelsComponent < ViewComponent::Base
      include LooksHelper

      renders_many :asides

      def call
        main = panel(content, class: look(:form, :main))
        tag.div(class: look(:form, :panels)) do
          asides? ? main + tag.div(safe_join(asides.map { panel(it.to_s) }), class: look(:form, :aside)) : main
        end
      end

      private

      def panel(fields, **)
        render(Ui::SurfaceComponent.new(padding: :lg, **)) { render(BodyComponent.new) { fields } }
      end
    end

    # The submit and cancel buttons at the end of a form; they wrap on a narrow screen. In a dialog or a
    # section they follow a rule. `bar:` puts them on a Surface of their own, which stays at the foot of the
    # screen while a page's form scrolls.
    class ActionsComponent < ViewComponent::Base
      include LooksHelper

      def initialize(bar: false)
        super()
        @bar = bar
      end

      def call
        return tag.footer(class: look(:form, :bar)) { render(Ui::SurfaceComponent.new(padding: :md)) { buttons } } if @bar

        tag.footer(class: look(:stack, gap: 4)) do
          render(Ui::SeparatorComponent.new) + buttons
        end
      end

      private

      def buttons = tag.div(content, class: look(:row, gap: 3, wrap: true, justify: :end))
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
        tag.section(class: look(:stack, gap: 6)) do
          safe_join([ tag.div(class: look(:stack, gap: 2)) do
                        render(Ui::HeadingComponent.new(level: 2, size: :md)) { @title } +
                          render(Ui::TextComponent.new(size: :md, tag: :p)) { @description }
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
      view_context.form_with(**@options, builder: Ui::FormBuilder, html: html.merge(class: look(:stack, gap: 6, class: html[:class]))) do |builder|
        view_context.capture(builder, &@form)
      end
    end
  end
end
