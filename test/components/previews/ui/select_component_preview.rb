# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A select for one attribute of an admin form, from choices or from records, in the admin
  # form's surface: the ui-sdk Select, whose trigger is as tall as an input.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.select`, `f.collection_select`), app/views/admin/sessions/_form.html.erb, app/views/admin/slots/_form.html.erb, app/views/admin/sliders/_form.html.erb and 4 more
  # @display theme admin
  class SelectComponentPreview < ViewComponent::Preview
    # Choices from a list holding the record's value, or blank when it has none.
    # @param include_blank toggle
    def default(include_blank: true)
      agenda = Session.new(translated_language: include_blank ? nil : "EN")
      in_card(Ui::SelectComponent.new(object_name: :session, method: :translated_language,
                                      choices: [ %w[中文 ZH], %w[英文 EN] ], options: { include_blank:, object: agenda }))
    end

    # Choices from a collection of records, with the record's day chosen; a multiple select takes
    # several values, as a session picks its speakers.
    # @param multiple toggle
    def collection(multiple: false)
      if multiple
        in_card(Ui::SelectComponent.new(object_name: :session, method: :room_ids, collection: rooms, multiple: true))
      else
        in_card(Ui::SelectComponent.new(object_name: :slot, method: :day_id, collection: days,
                                        options: { include_blank: true, object: Slot.new(day_id: 2) }))
      end
    end

    # The same select in the front theme.
    # @display theme front
    def front
      in_card(Ui::SelectComponent.new(object_name: :session, method: :translated_language,
                                      choices: [ %w[中文 ZH], %w[英文 EN] ], options: { include_blank: true }))
    end

    private

    def days
      [ Date.new(2026, 7, 15), Date.new(2026, 7, 16) ].each_with_index.map { |date, index| Day.new(id: index + 1, label: "Day #{index + 1}", date:) }
    end

    def rooms
      %w[主舞台 第一會議室 第二會議室].each_with_index.map { |name, index| Room.new(id: index + 1, name:) }
    end

    def in_card(component)
      render_with_template(template: "ui/form_component_preview/in_card", locals: { component: })
    end
  end
end
