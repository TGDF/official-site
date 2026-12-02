# frozen_string_literal: true

When('I select options in the {string} form') do |form, table|
  table.rows.each do |key, option|
    select option, from: "#{form}_#{key}"
  end
end

When('I fill the {string} form') do |form, table|
  table.rows.each do |key, value|
    field = "#{form}_#{key}"

    if find("##{field}").tag_name == 'lexxy-editor'
      fill_in_rich_text field, with: value
    else
      fill_in field, with: value
    end
  end
end

When('I check options in the {string} form') do |form, table|
  table.rows.each do |(key)|
    check "#{form}_#{key}"
  end
end

When('I attach files in the {string} form') do |form, table|
  table.rows.each do |key, value|
    attach_file(
      "#{form}_#{key}",
      Rails.root.join("spec/support/brands/logos/#{value}")
    )
  end
end
