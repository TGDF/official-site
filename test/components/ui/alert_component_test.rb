# frozen_string_literal: true

require "test_helper"

module Ui
  class AlertComponentTest < ViewComponent::TestCase
    test "announces an alert flash at once" do
      render_inline(AlertComponent.for_flash("alert", "Failed"))

      assert_selector "[role=alert][aria-live=assertive].bg-destructive-muted", text: "Failed"
    end

    test "announces other flashes politely" do
      render_inline(AlertComponent.for_flash("unknown", "Note"))

      assert_selector "[role=alert][aria-live=polite].bg-info-muted", text: "Note"
    end

    test "names its dismiss button and shows its keyboard focus" do
      render_inline(AlertComponent.for_flash("notice", "Saved", auto_dismiss: true))

      assert_selector "[data-controller=flash-message][data-auto-dismiss=true] button[aria-label]"
      assert_selector "button.focus-visible\\:ring-ring"
    end

    test "floats without a dismiss button" do
      render_inline(AlertComponent.for_flash("notice", "Saved", floating: true))

      assert_selector ".fixed.inset-x-4[role=alert]", text: "Saved"
      assert_no_selector "button"
      assert_no_selector "[data-controller]"
    end

    test "changes only the placement with the mode" do
      inline = alert_classes(floating: false)
      floating = alert_classes(floating: true)

      assert_equal inline, floating - AlertComponent::MODES[:floating].split
      assert_equal alert_messages(floating: false), alert_messages(floating: true)
    end

    test "changes only the status colours with the variant" do
      info = alert_classes(variant: :info)
      success = alert_classes(variant: :success)

      assert_equal info - AlertComponent::VARIANTS[:info][:frame].split, success - AlertComponent::VARIANTS[:success][:frame].split
    end

    private

    def alert_classes(**)
      render_inline(AlertComponent.new(message: "Saved", **)).at_css("[role=alert]")[:class].split
    end

    def alert_messages(**)
      render_inline(AlertComponent.new(message: "Saved", **)).at_css("span")[:class]
    end
  end
end
