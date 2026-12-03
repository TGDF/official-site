# frozen_string_literal: true

module Ui
  # The fields of a form, one rhythm apart. Wider screens may set them in columns; a field
  # that spans them is placed by the form.
  class FormBodyComponent < ViewComponent::Base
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
end
