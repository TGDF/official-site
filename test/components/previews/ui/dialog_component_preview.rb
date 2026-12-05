# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A modal holding a form under a title. The agenda editor loads a form into a turbo-frame, and the
  # form arrives inside this dialog, which opens itself over the page.
  #
  # - Level: Component
  # - Kind: Dialogs
  # - Used in: app/helpers/admin/page_helper.rb
  class DialogComponentPreview < ViewComponent::Preview
    # The dialog as the agenda editor opens it, with a line of text in place of the form.
    # @param title text
    # @param body text
    def default(title: "編輯時段", body: "時段的表單在這裡")
      render(Ui::DialogComponent.new(title:, close: "關閉")) { body }
    end
  end
end
