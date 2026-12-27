# frozen_string_literal: true

module Ui
  # @logical_path organisms
  #
  # A focused task over the page on ui-sdk Dialog: a form under a title, on a modal card over a scrim.
  # The agenda editor loads a form into a turbo-frame, and the form arrives inside this dialog, which
  # opens itself over the page.
  #
  # - Level: Organism
  # - Kind: Dialogs
  # - Used in: app/helpers/admin/page_helper.rb, app/components/agenda/panel_component.html.erb
  class DialogComponentPreview < ViewComponent::Preview
    # The dialog as the agenda editor opens it, with a line of text in place of the form.
    # @param title text
    # @param body text
    def default(title: "編輯時段", body: "時段的表單在這裡")
      render(Ui::DialogComponent.new(title:, close: "關閉")) { body }
    end

    # An edit dialog with actions beside the close button, in the order they are added; the
    # admin's edit panels add one, to delete the record.
    # @param duplicate text
    # @param destroy text
    def with_actions(duplicate: "複製", destroy: "刪除")
      render_with_template(locals: { duplicate:, destroy: })
    end

    # A dialog that waits for its trigger: in the corner it stands beside the page from lg up and is a sheet
    # below it.
    # @param placement select {{ DesignSystem.registry.values(:dialog, :placement) }}
    # @param title text
    def triggered(placement: :corner, title: "篩選議程")
      render(Ui::DialogComponent.new(title:, close: "關閉", placement: placement.to_sym)) do |dialog|
        dialog.with_trigger { tag.ui_dialog_trigger(render(Ui::ButtonComponent.new) { "篩選" }) }
        dialog.with_footer { render(Ui::ButtonComponent.new(size: :lg)) { "看 12 場議程" } }
        "篩選的選項在這裡"
      end
    end
  end
end
