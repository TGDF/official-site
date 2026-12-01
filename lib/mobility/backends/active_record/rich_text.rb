# frozen_string_literal: true

require "mobility/backends/active_record/key_value"

module Mobility
  module Backends
    module ActiveRecord
      # Stores each locale of a translated attribute as an ActionText::RichText row, so the
      # attribute behaves like +has_rich_text+ per locale while Mobility keeps fallbacks and
      # locale accessors. See docs/tenant/migrate_rich_text.md.
      #
      #   translates :content, backend: Mobility::Backends::ActiveRecord::RichText
      class RichText < KeyValue
        def self.configure(options)
          options[:class_name] ||= "ActionText::RichText"
          options[:association_name] ||= :rich_text_translations
          options[:key_column] ||= :name
          options[:value_column] ||= :body
          options[:belongs_to] ||= :record
          super
        end

        # The default also clears Mobility's own translation tables, which this app does not
        # have; Mobility exposes this method for backends to override (mobility#528).
        def self.define_after_destroy_callback(klass)
          backend = self
          klass.after_destroy { backend.class_name.where(backend.belongs_to => self).destroy_all }
        end

        # The locale's row itself, so forms, rendering and blank checks behave as they do for a
        # stock rich text; nil when the locale has none. Reading never builds a row: Mobility's
        # dirty tracking reads every locale while saving, and a row built then would be saved.
        def read(locale, **)
          translations.find { |translation| translation.name == attribute && translation.locale == locale.to_s }
        end
      end
    end
  end
end
