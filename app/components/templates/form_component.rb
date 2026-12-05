# frozen_string_literal: true

module Templates
  # A page holding one Form, given as content. On a page, the title is the page's h1, the
  # switch between the record's locales sits above the card, and the form rests on the card.
  # Centred, as the sign-in, the title is centred inside a narrow card above the form, its hint a caption,
  # and a secondary action, such as a way back, is centred under the form.
  class FormComponent < ViewComponent::Base
    include LooksHelper

    renders_one :tabs
    renders_one :secondary_action

    def initialize(title:, description: nil, layout: :page)
      super()
      @title = title
      @description = description
      @layout = layout
    end

    def centered?
      @layout == :centered
    end

    def header
      render Ui::PageHeaderComponent.new(title: @title, description: @description, context: centered? ? :card : :page)
    end
  end
end
