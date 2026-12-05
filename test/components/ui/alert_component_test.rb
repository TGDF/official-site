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

    test "frames every status alike, without an accent stripe" do
      render_inline(AlertComponent.for_flash("alert", "Failed"))

      assert_selector "[role=alert].border.border-border.rounded-surface:not([class*=border-l])"
    end

    test "floats without a dismiss button" do
      render_inline(AlertComponent.for_flash("notice", "Saved", mode: :floating))

      assert_selector ".fixed.inset-x-4.z-overlay.shadow-floating[role=alert]", text: "Saved"
      assert_no_selector "button"
      assert_no_selector "[data-controller]"
    end

    test "lists what it reports under the message and stays until it is fixed" do
      render_inline(AlertComponent.new(variant: :destructive, message: "2 errors", dismissible: false)) { "<ul><li>Name is blank</li></ul>".html_safe }

      assert_selector "[role=alert].bg-destructive-muted:not([data-controller]) li", text: "Name is blank"
      assert_no_selector "button"
    end

    test "renders a form's errors as a destructive alert" do
      record = Room.new.tap(&:validate)
      render_inline(FormErrorsComponent.new(record))

      assert_selector "[role=alert].bg-destructive-muted span", text: record.errors.count.to_s
      assert_selector "[role=alert] li", text: record.errors.full_messages.first
    end

    test "changes only the placement with the mode" do
      inline = alert_classes(mode: :inline)
      floating = alert_classes(mode: :floating)

      assert_equal inline, floating - AlertComponent::MODES[:floating].split
      assert_equal alert_messages(mode: :inline), alert_messages(mode: :floating)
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
