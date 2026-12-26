# frozen_string_literal: true

require "test_helper"

module Ui
  class FormBuilderTest < ViewComponent::TestCase
    test "labels a field and styles its control" do
      render_form(Room.new) { |f| f.field(:name, hint: "Shown on the agenda") { f.text_field :name } }

      assert_selector "ui-field.flex-col.gap-2 > ui-field-label > label[for=room_name]"
      assert_selector "ui-field-label + input#room_name.border-input"
      assert_selector "ui-field-description > p", text: "Shown on the agenda"
    end

    test "labels a field with the given text" do
      render_form(Session.new) { |f| f.field(:room_id, label: "Room") { f.text_field :room_id } }

      assert_selector "label[for=session_room_id]", text: "Room"
    end

    test "submits through a button" do
      render_form(Room.new) { |f| f.submit "Save" }

      assert_selector "button[type=submit][name=commit]", text: "Save"
    end

    test "lists validation errors as an alert" do
      room = Room.new
      room.errors.add(:name, :blank)
      render_form(room, &:errors)

      assert_selector "[role=alert] li", count: 1
    end

    test "renders no errors for a valid record" do
      render_form(Room.new, &:errors)

      assert_no_selector "[role=alert]"
    end

    test "marks an invalid attribute's field and shows its error, keeping the control unwrapped" do
      room = Room.new.tap(&:validate)
      render_form(room) { |f| f.field(:name) { f.text_field :name } }

      assert_selector "ui-field[invalid] > ui-field-label + input#room_name + ui-field-error", text: room.errors[:name].first
      assert_no_selector ".field_with_errors"
    end

    test "puts a checkbox before its label, one gap apart" do
      render_form(MenuItem.new) { |f| f.check_box_field :visible }

      assert_selector "ui-field div.flex.gap-2 > ui-checkbox#menu_item_visible + ui-field-label > label[for=menu_item_visible]"
    end

    test "lists a labelled checkbox per record in a group sending the checked ones as an array" do
      rooms = [ Room.new(id: 1, name: "A"), Room.new(id: 2, name: "B") ]
      render_form(Session.new) { |f| f.collection_check_boxes(:room_ids, rooms, :id, :name, checked: [ "2" ]) }

      assert_selector "ui-checkbox-group[name='session[room_ids][]'][default-value='2'] ui-checkbox#session_room_ids_1[value='1'] + label[for=session_room_ids_1]",
                      text: "A"
      assert_selector "ui-checkbox#session_room_ids_2[data-checked]"
      assert_no_selector "ui-checkbox#session_room_ids_1[data-checked]"
    end

    test "lists a labelled radio per option in a group sending the checked one" do
      options = [ %w[draft 草稿], %w[published 發布] ]
      render_form(News.new(status: :published)) { |f| f.collection_radio_buttons(:status, options, :first, :last, {}, { aria: { label: "狀態" } }) }

      assert_selector "ui-radio-group[name='news[status]'][default-value=published][aria-label=狀態] label", count: 2
      assert_selector "label:has(ui-radio[value=published][data-checked])", text: "發布"
      assert_selector "label:has(ui-radio[value=draft]:not([data-checked]))", text: "草稿"
    end

    test "renders selects and file inputs as ui-sdk elements" do
      render_form(Speaker.new) do |f|
        f.select(:name, %w[A B]) + f.collection_select(:slug, [ Room.new(id: 1, name: "A") ], :id, :name) + f.file_field(:avatar)
      end

      assert_selector "ui-select[name='speaker[name]']"
      assert_selector "ui-select[name='speaker[slug]'] ui-select-item[value='1']", visible: :all
      assert_selector "ui-file-input[name='speaker[avatar]']"
      assert_no_selector "[skip_default_ids], [allow_method_names_outside_object]"
    end

    test "spaces the fields of the form body" do
      render_form(Room.new) { |f| f.body(columns: 2) { f.field(:name) { f.text_field :name } } }

      assert_selector "div.grid.md\\:grid-cols-2 > ui-field label[for=room_name]"
    end

    test "groups fields under a titled section ending in its own submit" do
      render_form(Room.new) { |f| f.section(title: "一般", description: "基本設定") { f.body { f.field(:name) { f.text_field :name } } } }

      assert_selector "section > div > h2 + p", text: "基本設定"
      assert_selector "section > div + div ui-field label[for=room_name]"
      assert_selector "section > div + footer button[type=submit]"
    end

    test "shows an attached image above its remove checkbox" do
      speaker = speakers(:speaker)
      speaker.avatar.attach(io: file_fixture("Aotoki.jpg").open, filename: "Aotoki.jpg")
      render_form(speaker) { |f| f.image_field :avatar, variant: :v1 }

      assert_selector "ui-file-input button#speaker_avatar"
      assert_selector "img[alt=''][width='384'] + ui-field ui-checkbox#speaker_remove_avatar"
    end

    test "leaves out the preview without an attachment" do
      render_form(Speaker.new) { |f| f.image_field :avatar, variant: :v1 }

      assert_no_selector "img"
    end

    test "sends a form with a file input as multipart" do
      render_form(Speaker.new) { |f| f.image_field :avatar, variant: :v1 }

      assert_selector "form[enctype='multipart/form-data']"
    end

    private

    def render_form(record, &block)
      render_in_view_context do
        form_with(model: record, url: "/rooms", builder: Ui::FormBuilder) { |f| block.call(f) }
      end
    end
  end
end
