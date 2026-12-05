# frozen_string_literal: true

module Ui
  # A select for one attribute, from choices or from a collection of records: the ui-sdk Select,
  # a trigger button as tall as an input over a popup list. It submits through the form once
  # upgraded, after a hidden field holding the value a native select would send unchanged — the
  # record's value, else the blank choice, else the first — so the value it sends wins. A multiple
  # select sends Rails' empty value first, so clearing every choice still clears the attribute.
  class SelectComponent < ViewComponent::Base
    TRIGGER = "flex items-center justify-between gap-2 bg-background px-3 text-left cursor-pointer " \
              "data-placeholder:text-muted-foreground".freeze
    VALUE = "truncate"
    CONTENT = "z-overlay max-h-(--available-height) min-w-(--anchor-width) overflow-auto rounded-surface border border-border " \
              "bg-popover p-1 text-foreground shadow-floating"
    ITEM = "flex h-8 cursor-pointer items-center justify-between gap-2 rounded-control px-3 text-body " \
           "data-highlighted:bg-accent data-highlighted:text-accent-foreground #{States::DISABLED}".freeze
    INDICATOR = "hidden text-primary data-selected:inline-flex"

    def initialize(object_name:, method:, choices: nil, collection: nil, value_method: :id, text_method: :name,
                   options: {}, **html)
      super()
      @object_name = object_name
      @method = method
      @choices = choices
      @collection = collection
      @value_method = value_method
      @text_method = text_method
      @options = options
      @multiple = html.delete(:multiple) == true
      @html = html
    end

    def call
      safe_join([ hidden_value, select ])
    end

    private

    def select
      tag.ui_select(name:, multiple: @multiple || nil, "default-value": default_value, placeholder: prompt,
                    disabled: @html[:disabled], required: @html[:required], form: @html[:form]) do
        safe_join([ trigger, content ])
      end
    end

    def trigger
      tag.ui_select_trigger do
        tag.button(type: "button", **@html.except(:disabled, :required, :form), id: @html.fetch(:id) { field_id(@object_name, @method) },
                                   class: class_names(InputComponent::BASE, InputComponent::LINE, TRIGGER, @html[:class])) do
          safe_join([ tag.ui_select_value(class: VALUE), render(Ui::IconComponent.new(name: "chevron-down", size: :sm, tone: :muted)) ])
        end
      end
    end

    def content
      tag.ui_select_content(class: CONTENT) do
        safe_join(items.map { |text, value| item(text, value) })
      end
    end

    def item(text, value)
      tag.ui_select_item(value:, label: text.presence, class: ITEM) do
        safe_join([ tag.span(text), tag.ui_select_item_indicator(render(Ui::IconComponent.new(name: "check", size: :sm)), class: INDICATOR) ])
      end
    end

    def hidden_value
      if @multiple
        hidden_field_tag(name, "", id: nil, autocomplete: "off", form: @html[:form]) unless @options[:include_hidden] == false
      else
        hidden_field_tag(name, default_value, id: nil, autocomplete: "off", form: @html[:form])
      end
    end

    def name
      @html[:name] || field_name(@object_name, @method, multiple: @multiple)
    end

    # Each choice as its text and the value it submits, the blank one first when the select offers it.
    def items
      @items ||= [ (blank_item if blank?), *choices ].compact
    end

    def choices
      if @collection
        @collection.map { |record| [ value_for(record, @text_method).to_s, value_for(record, @value_method).to_s ] }
      else
        @choices.to_a.map { |choice| Array(choice).then { |text, value = text| [ text.to_s, value.to_s ] } }
      end
    end

    def value_for(record, method)
      method.respond_to?(:call) ? method.call(record) : record.public_send(method)
    end

    def blank?
      @options[:include_blank].present? || (@options[:prompt].present? && selected.empty?)
    end

    def blank_item
      text = [ @options[:include_blank], @options[:prompt] ].find { |option| option.is_a?(String) }
      [ text || prompt, "" ]
    end

    def prompt
      I18n.t("helpers.select.prompt")
    end

    # What a native select sends untouched: the chosen values it lists, else its first option.
    def default_value
      values = items.map(&:last)
      chosen = selected & values
      return chosen.join(",") if @multiple

      chosen.first || values.first || ""
    end

    def selected
      value = @options.key?(:selected) ? @options[:selected] : @options[:object].try(@method)
      Array(value).compact.map(&:to_s)
    end
  end
end
