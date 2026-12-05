# frozen_string_literal: true

module Ui
  # A select for one attribute, from choices or from a collection of records. It shares the
  # input's box: a single select is one line tall and keeps room on the right for the chevron
  # @tailwindcss/forms draws; a multiple select lists its options like a text area.
  class SelectComponent < ViewComponent::Base
    MULTIPLE = { false => "#{InputComponent::LINE} pl-3 pr-8", true => "#{InputComponent::AREA} px-3" }.freeze

    def initialize(object_name:, method:, choices: nil, collection: nil, value_method: :id, text_method: :name,
                   options: {}, **html)
      super()
      @object_name = object_name
      @method = method
      @choices = choices
      @collection = collection
      @value_method = value_method
      @text_method = text_method
      @options = options
      padding = MULTIPLE.fetch(html[:multiple] == true)
      @html = html.merge(class: class_names(InputComponent::BASE, padding, html[:class]))
    end

    def call
      if @collection
        collection_select(@object_name, @method, @collection, @value_method, @text_method, @options, @html)
      else
        select(@object_name, @method, @choices, @options, @html)
      end
    end
  end
end
