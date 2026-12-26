# frozen_string_literal: true

require "test_helper"

module Ui
  class AlertComponentTest < ViewComponent::TestCase
    test "announces an alert flash at once" do
      render_inline(AlertComponent.for_flash("alert", "Failed"))

      assert_selector "[role=alert][aria-live=assertive]", text: "Failed"
      assert_selector "[role=alert][data-tone=destructive]"
    end

    test "announces other flashes politely" do
      render_inline(AlertComponent.for_flash("unknown", "Note"))

      assert_selector "[role=alert][aria-live=polite]", text: "Note"
      assert_selector "[role=alert][data-tone=info]"
    end

    test "shows the status's icon beside its message" do
      render_inline(AlertComponent.for_flash("warning", "Check"))

      assert_selector "[role=alert] svg[data-icon=triangle-alert] + span", text: "Check"
    end

    test "lists what it reports under the message and stays until it is fixed" do
      render_inline(AlertComponent.new(tone: :destructive, message: "2 errors")) { "<ul><li>Name is blank</li></ul>".html_safe }

      assert_selector "[role=alert] li", text: "Name is blank"
      assert_no_selector "button"
    end

    test "renders a form's errors as a destructive alert" do
      record = Room.new.tap(&:validate)
      render_inline(FormErrorsComponent.new(record))

      assert_selector "[role=alert][aria-live=assertive] span", text: record.errors.count.to_s
      assert_selector "[role=alert] li", text: record.errors.full_messages.first
    end
  end
end
