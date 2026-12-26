# frozen_string_literal: true

module Templates
  # A page about one person: their picture over the foot of the page's Hero, their name as the h1
  # on a bar over the picture's corner, and their title and description, given as content, on a quiet panel;
  # then what they take part in, under its own title. Side by side on large screens, the picture above the
  # panel on smaller ones.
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
