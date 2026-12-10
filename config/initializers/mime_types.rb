# frozen_string_literal: true

# Be sure to restart your server when you modify this file.

# Add new mime types for use in respond_to blocks:
# Mime::Type.register "text/richtext", :rtf

# Markdown pages are text, not HTML: their templates print values as written instead of HTML-escaped.
ActionView::Template::Handlers::ERB.escape_ignore_list += [ "text/markdown" ]
