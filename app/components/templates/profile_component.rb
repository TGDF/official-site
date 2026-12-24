# frozen_string_literal: true

module Templates
  # A page about one person: their picture beside their name as the page's h1, their title and their
  # description, given as content; then what they take part in, on the strip across the page under its
  # own title. Side by side on large screens, the picture above the rest on smaller ones.
  class ProfileComponent < ViewComponent::Base
    include LooksHelper

    # What the person takes part in, given as content: a list on the strip under its title and a rule.
    class SessionsComponent < ViewComponent::Base
      include LooksHelper

      def initialize(title:, **html)
        super()
        @title = title
        @html = html
      end

      def call
        render(Ui::StripComponent.new(tag: :section, padding: :part, **@html, class: look(:profile, :sessions))) do
          tag.div(class: look(:profile, :sessions_inner)) do
            safe_join([ render(Ui::HeadingComponent.new(level: 2, role: :headline, class: look(:profile, :sessions_title))) { @title },
                        render(Ui::SeparatorComponent.new(variant: :inherit, class: look(:profile, :sessions_rule))),
                        tag.div(content, class: look(:profile, :sessions_list)) ])
          end
        end
      end
    end

    renders_one :media
    renders_one :sessions, SessionsComponent

    def initialize(name:, title: nil, **html)
      super()
      @name = name
      @title = title
      @html = html
    end
  end
end
