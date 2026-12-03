# frozen_string_literal: true

module Ui
  # A file input for one attachment of an admin form.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.file_field`, `f.image_field`), app/views/admin/sites/_form.html.erb, app/views/admin/speakers/_form.html.erb, app/views/admin/sliders/_form.html.erb and 4 more
  # @display theme admin
  class FileInputComponentPreview < ViewComponent::Preview
    # A file input with no file chosen.
    def default
      render(Ui::FileInputComponent.new(object_name: :speaker, method: :avatar))
    end
  end
end
