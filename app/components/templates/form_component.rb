# frozen_string_literal: true

module Templates
  # An admin page holding one Form, given as content: the title is the page's h1, and the switch
  # between the record's locales sits above the surface the form rests on.
  class FormComponent < ViewComponent::Base
    include LooksHelper

    renders_one :tabs

    def initialize(title:, description: nil)
      super()
      @title = title
      @description = description
    end
  end
end
