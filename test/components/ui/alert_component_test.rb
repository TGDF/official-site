# frozen_string_literal: true

require "test_helper"

module Ui
  class AlertComponentTest < ViewComponent::TestCase
    test "announces an alert flash at once" do
      render_inline(AlertComponent.for_flash("alert", "Failed"))

      assert_selector "[role=alert][aria-live=assertive]", text: "Failed"
      assert_selector ".bg-destructive-muted"
    end

    test "announces other flashes politely" do
      render_inline(AlertComponent.for_flash("unknown", "Note"))

      assert_selector "[role=alert][aria-live=polite] .bg-info-muted", text: "Note"
    end

    test "names its dismiss button" do
      render_inline(AlertComponent.for_flash("notice", "Saved", auto_dismiss: true))

      assert_selector "[data-auto-dismiss=true] button[aria-label]"
    end

    test "floats without a dismiss button" do
      render_inline(AlertComponent.for_flash("notice", "Saved", floating: true))

      assert_selector ".fixed[role=alert]", text: "Saved"
      assert_no_selector "button"
    end
  end
end
