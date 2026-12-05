# frozen_string_literal: true

require "test_helper"

module Ui
  class FormErrorsComponentTest < ViewComponent::TestCase
    test "lists each error in the destructive alert's list" do
      record = Room.new.tap(&:validate)
      render_inline(FormErrorsComponent.new(record))

      assert_equal DesignSystem.registry.look(:alert, :list), page.find("[role=alert] ul")[:class]
      assert_selector "[role=alert] ul li", count: record.errors.count
    end

    test "renders nothing for a valid record" do
      render_inline(FormErrorsComponent.new(Room.new))

      assert_no_selector "[role=alert]"
    end
  end
end
