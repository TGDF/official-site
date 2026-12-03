# frozen_string_literal: true

require "test_helper"

module Ui
  class SelectComponentTest < ViewComponent::TestCase
    test "lists the choices" do
      render_inline(SelectComponent.new(object_name: :agenda, method: :language, choices: %w[ZH EN]))

      assert_selector "select#agenda_language.border-input option", count: 2
    end

    test "lists a collection of records" do
      render_inline(SelectComponent.new(object_name: :agenda, method: :room_id, collection: [ Room.new(id: 7, name: "R7") ],
                                        options: { include_blank: true }))

      assert_selector "select#agenda_room_id option[value='7']", text: "R7"
      assert_selector "select#agenda_room_id option[value='']"
    end
  end
end
