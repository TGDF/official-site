# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A file input for one attachment of an admin form: the ui-sdk File Input, opened by a button that
  # looks like an outline button, with the chosen file's name after it.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.file_field`, `f.image_field`), app/views/admin/sites/_form.html.erb, app/views/admin/speakers/_form.html.erb, app/views/admin/sliders/_form.html.erb and 4 more
  # @display theme admin
  # @display max_width 400px
  class FileInputComponentPreview < ViewComponent::Preview
    # A file input with no file chosen; an invalid one has a destructive button, as after a save
    # that left a required image out.
    # @param invalid toggle
    def default(invalid: false)
      render(Ui::FileInputComponent.new(object_name: :speaker, method: :avatar, aria: { invalid: invalid.presence }))
    end
  end
end
