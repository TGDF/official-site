# frozen_string_literal: true

module Templates
  # A page about one person, given as content over the foot of its Hero, then what they take part in, under its
  # own title.
  class ProfileComponent < ViewComponent::Base
    include LooksHelper

    # What the person takes part in, given as content: a list under its title.
    class SessionsComponent < ViewComponent::Base
      include LooksHelper

      def initialize(title:, **html)
        super()
        @title = title
        @html = html
      end

      def call
        tag.section(**@html, class: look(:profile, :sessions, class: @html[:class])) do
          render(Ui::SectionHeaderComponent.new(title: @title, level: 2)) + tag.div(content, class: look(:profile, :sessions_list))
        end
      end
    end

    renders_one :hero, "HeroComponent"
    renders_one :sessions, SessionsComponent

    def call
      # The content runs first, as it is where a caller fills the slots.
      person = content
      safe_join([ hero, tag.div(person, class: look(:profile)), sessions ].compact)
    end
  end
end
