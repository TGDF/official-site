# frozen_string_literal: true

module System
  # Fills a model's form by attribute: the field for :name in the :room form is #room_name.
  module Forms
    def fill_in_form(form, **values)
      values.each do |key, value|
        field = "#{form}_#{key}"
        if find("##{field}").tag_name == "lexxy-editor"
          fill_in_rich_text field, with: value
        else
          fill_in field, with: value
        end
      end
    end

    # Opens the edit form of the table row that holds the text, fills it in and saves it.
    def edit_row(row_text, form, submit:, **values)
      click_on_row row_text, "編輯"
      fill_in_form form, **values
      submit_with submit
    end

    def select_in_form(form, **options)
      options.each { |key, option| select_option option, from: "#{form}_#{key}" }
    end

    def check_in_form(form, *keys)
      keys.each { |key| find("label[for='#{form}_#{key}']").click }
    end

    # Attaches files from test/fixtures/files.
    def attach_in_form(form, **files)
      files.each { |key, name| attach_file_to "#{form}_#{key}", name }
    end

    # Opens a ui-sdk select from its trigger and picks the option, as a person does.
    def select_option(option, from:)
      trigger = find("##{from}")
      trigger.click
      trigger.ancestor("ui-select").find("ui-select-item", text: option, exact_text: true).click
    end

    # Checks a ui-sdk checkbox through its label, which a person clicks.
    def check_label(text)
      find("label", text:, exact_text: true).click
    end

    # Chooses a file from test/fixtures/files through a ui-sdk file input's trigger.
    def attach_file_to(trigger, name)
      attach_file(file_fixture(name)) { find("##{trigger}").click }
    end
  end
end
