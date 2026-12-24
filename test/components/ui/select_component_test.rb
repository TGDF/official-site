# frozen_string_literal: true

require "test_helper"

module Ui
  class SelectComponentTest < ViewComponent::TestCase
    test "lists the choices in a ui-sdk select named for the attribute" do
      render_inline(SelectComponent.new(object_name: :agenda, method: :language, choices: [ %w[中文 ZH], %w[英文 EN] ]))

      assert_selector "ui-select[name='agenda[language]'] ui-select-content[hidden] ui-select-item", count: 2, visible: :all
      assert_selector "ui-select-item[value='EN']", text: "英文", visible: :all
    end

    test "opens from a trigger with the attribute's id, drawn like an input" do
      render_inline(SelectComponent.new(object_name: :agenda, method: :language, choices: %w[ZH EN]))

      trigger = page.find("ui-select-trigger > button#agenda_language[type=button]")[:class].split

      assert_empty registry.look(:input, kind: :line).split - trigger
    end

    test "draws its popup as a floating card and each choice as a menu item" do
      render_inline(SelectComponent.new(object_name: :agenda, method: :language, choices: %w[ZH EN]))

      assert_equal registry.look(:select, :content), page.find("ui-select-content", visible: :all)[:class]
      assert_empty registry.look(:surface, variant: :floating).split - page.find("ui-select-content", visible: :all)[:class].split
      assert_empty registry.look(:menu_item).split - page.first("ui-select-item", visible: :all)[:class].split
    end

    test "lists a collection of records after its blank choice" do
      render_inline(SelectComponent.new(object_name: :agenda, method: :room_id, collection: [ Room.new(id: 7, name: "R7") ],
                                        options: { include_blank: true }))

      assert_selector "ui-select-item:first-child[value='']", visible: :all
      assert_selector "ui-select-item[value='7']", text: "R7", visible: :all
    end

    test "starts at the record's value and sends it unchanged before the select's own" do
      render_inline(SelectComponent.new(object_name: :session, method: :language, choices: %w[ZH EN],
                                        options: { object: Session.new(language: "EN") }))

      assert_selector "input[type=hidden][name='session[language]'][value='EN'] + ui-select[default-value='EN']", visible: :all
    end

    test "starts at the first choice without a value, as a native select does" do
      render_inline(SelectComponent.new(object_name: :slot, method: :day_id, collection: [ Day.new(id: 3, label: "D3") ],
                                        text_method: :label, options: { object: Slot.new }))

      assert_selector "input[type=hidden][value='3'] + ui-select[default-value='3']", visible: :all
    end

    test "takes several values after Rails' empty one" do
      rooms = [ Room.new(id: 1, name: "A"), Room.new(id: 2, name: "B") ]
      render_inline(SelectComponent.new(object_name: :session, method: :room_ids, collection: rooms, multiple: true,
                                        options: { selected: [ 1, 2 ] }))

      assert_selector "input[type=hidden][name='session[room_ids][]'][value=''] + ui-select[multiple][default-value='1,2']", visible: :all
    end

    private

    def registry = DesignSystem.registry
  end
end
