# frozen_string_literal: true

require "test_helper"

module Ui
  class ToastComponentTest < ViewComponent::TestCase
    test "hands each flash to the toast controller as its ui-sdk type, timing only notices" do
      render_inline(ToastComponent.new(flash: { "notice" => "Saved", "alert" => "Refused", "other" => "Note" }))

      messages = JSON.parse(page.find("[data-controller=toast]", visible: :all)["data-toast-messages-value"])
      assert_equal [ { "type" => "success", "title" => "Saved", "timed" => true },
                     { "type" => "error", "title" => "Refused", "timed" => false },
                     { "type" => "info", "title" => "Note", "timed" => false } ], messages
    end

    test "keeps its named region through visits and morphs" do
      render_inline(ToastComponent.new(flash: {}))

      assert_selector "ui-toast-region#toasts[data-turbo-permanent][aria-label='通知'][data-toast-target=region]", visible: :all
    end

    test "draws each toast as a floating card with an icon per status, the message part and a named dismiss" do
      render_inline(ToastComponent.new(flash: {}))

      toast = Nokogiri::HTML4.fragment(rendered_content).at_css("ui-toast-region template ui-toast")
      assert_equal %w[success error warning info], toast.css(".bg-background.shadow-floating [data-toast-type]:has(> svg)").map { |icon| icon["data-toast-type"] }
      assert toast.at_css("ui-toast-title")
      assert toast.at_css("ui-toast-close button[aria-label='關閉訊息']")
    end
  end
end
