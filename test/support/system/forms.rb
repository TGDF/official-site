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
      options.each { |key, option| select option, from: "#{form}_#{key}" }
    end

    def check_in_form(form, *keys)
      keys.each { |key| check "#{form}_#{key}" }
    end

    # Attaches files from test/fixtures/files.
    def attach_in_form(form, **files)
      files.each { |key, name| attach_file "#{form}_#{key}", file_fixture(name) }
    end
  end
end
