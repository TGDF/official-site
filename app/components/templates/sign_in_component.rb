# frozen_string_literal: true

module Templates
  # A page of the sign-in, before the admin opens: a narrow card holding the title, its hint and one
  # form, given as content, with a secondary action, such as a way back, centred under the form.
  class SignInComponent < ViewComponent::Base
    include LooksHelper

    renders_one :secondary_action

    def initialize(title:, description: nil)
      super()
      @title = title
      @description = description
    end
  end
end
