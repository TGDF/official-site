# frozen_string_literal: true

# Rails wraps a control whose attribute failed validation in a div, which breaks the field's layout.
# The tag stays as Rails built it: Ui::FormBuilder hands the attribute's errors to its Field, which
# marks the control invalid and shows the messages under it.
Rails.application.config.action_view.field_error_proc = proc { |html_tag, _instance| html_tag }
