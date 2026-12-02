# frozen_string_literal: true

# Fills a Lexxy editor through its value property, as typing would. Rails 8.1's
# fill_in_rich_textarea only drives Trix, and the editor needs a JavaScript driver.
module RichTextInputHelper
  def fill_in_rich_text(id, with:)
    find("lexxy-editor##{id}").execute_script("this.value = arguments[0]", with)
  end
end
