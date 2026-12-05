/**
 * Admin Portal
 */
import { Turbo } from "@hotwired/turbo-rails"
import "../assets/javascripts/turbo_parts"
import "../assets/javascripts/elements/agenda_editor"
import "@ui-sdk/web/collapsible"
import "@ui-sdk/web/menu"
import "@ui-sdk/web/segmented-control"
import "@ui-sdk/web/tabs"
import "@ui-sdk/web/toolbar"

// ui-sdk form controls, upgraded from the markup Ui::FormBuilder renders
import "@ui-sdk/web/field"
import "@ui-sdk/web/checkbox"
import "@ui-sdk/web/select"
import "@ui-sdk/web/file-input"

// Stimulus
import { Application } from "@hotwired/stimulus"
import DisclosureController from "../assets/javascripts/controllers/disclosure_controller"
import FlashMessageController from "../assets/javascripts/controllers/flash_message_controller"
import ConfirmDialogController from "../assets/javascripts/controllers/confirm_dialog_controller"
import RoomRangeController from "../assets/javascripts/controllers/room_range_controller"
import DialogController from "../assets/javascripts/controllers/dialog_controller"
import TabsController from "../assets/javascripts/controllers/tabs_controller"
import AgendaEditorController from "../assets/javascripts/controllers/agenda_editor_controller"

// Initialize Stimulus
const application = Application.start()
application.register("disclosure", DisclosureController)
application.register("flash-message", FlashMessageController)
application.register("confirm-dialog", ConfirmDialogController)
application.register("room-range", RoomRangeController)
application.register("dialog", DialogController)
application.register("tabs", TabsController)
application.register("agenda-editor", AgendaEditorController)

// Lexxy, the Action Text editor; its toolbar keeps to what CKEditor offered
import * as Lexxy from "@37signals/lexxy"
import "@37signals/lexxy/stylesheets/lexxy.css"
import "../assets/stylesheets/lexxy-toolbar.css"

Lexxy.configure({
  default: {
    codeBlocks: false,
    inlineCode: false,
    toolbar: { upload: "image" }
  }
})
