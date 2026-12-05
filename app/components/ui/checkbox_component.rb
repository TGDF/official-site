# frozen_string_literal: true

module Ui
  # A checkbox for one attribute: the ui-sdk Checkbox, which is the control itself and submits
  # through the form once upgraded. Rails' hidden unchecked value comes first, so an unchecked box
  # still sends it and a checked one sends its value after it, which wins. `data-checked` is written
  # on the server too, so the box shows its state before the script upgrades it. Inside a
  # `group:` it leaves its name and default to the ui-sdk Checkbox Group around it.
  class CheckboxComponent < ViewComponent::Base
    BASE = "inline-flex size-4 shrink-0 cursor-pointer items-center justify-center rounded-control border border-input " \
           "bg-background text-primary-foreground data-checked:border-primary data-checked:bg-primary " \
           "data-indeterminate:border-primary data-indeterminate:bg-primary " \
           "#{States::FOCUS} #{States::DISABLED} #{States::INVALID}".freeze
    # A mixed parent of a group shows a dash instead of the check.
    INDICATOR = "group hidden data-checked:inline-flex data-indeterminate:inline-flex"

    def initialize(object_name:, method:, checked_value: "1", unchecked_value: "0", group: false, **options)
      super()
      @object_name = object_name
      @method = method
      @checked_value = checked_value
      @unchecked_value = unchecked_value
      @group = group
      @options = options
    end

    def call
      safe_join([ hidden_unchecked_value, checkbox ].compact)
    end

    private

    def checkbox
      tag.ui_checkbox(**attributes) do
        tag.ui_checkbox_indicator(class: INDICATOR, data: { checked: checked? || nil }) do
          tag.span(render(Ui::IconComponent.new(name: "check", size: :sm)), class: "contents group-data-indeterminate:hidden") +
            tag.span(render(Ui::IconComponent.new(name: "minus", size: :sm)), class: "hidden group-data-indeterminate:contents")
        end
      end
    end

    def attributes
      own = @group ? {} : { name:, "default-checked": checked? || nil }
      html = @options.except(:checked, :multiple, :include_hidden, :object)
      html.merge(own, id: html.fetch(:id) { field_id(@object_name, @method) }, value: @checked_value,
                      class: class_names(BASE, html[:class]), data: { checked: checked? || nil, **html.fetch(:data, {}) })
    end

    def hidden_unchecked_value
      return if @group || @unchecked_value.nil? || @options[:include_hidden] == false

      hidden_field_tag(name, @unchecked_value, id: nil, autocomplete: "off", form: @options[:form], disabled: @options[:disabled])
    end

    def name
      @options[:name] || field_name(@object_name, @method, multiple: @options[:multiple])
    end

    # Rails' own rule for a checked box: the attribute equals the checked value, or holds it.
    def checked?
      return @options[:checked] if @options.key?(:checked)

      value = @options[:object].try(@method)
      case value
      when true, false then value == @checked_value.present?
      when nil then false
      when String then value == @checked_value.to_s
      else value.respond_to?(:include?) ? value.include?(@checked_value) : value.to_i == @checked_value.to_i
      end
    end
  end
end
