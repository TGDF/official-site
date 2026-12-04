# frozen_string_literal: true

require "test_helper"

module Ui
  class FormBuilderTest < ViewComponent::TestCase
    test "labels a field and styles its control" do
      render_form(Room.new) { |f| f.field(:name, hint: "Shown on the agenda") { f.text_field :name } }

      assert_selector "div.flex-col.gap-2 > label[for=room_name] + input#room_name"
      assert_selector "input#room_name.border-input"
      assert_selector "p", text: "Shown on the agenda"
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

    test "keeps the label next to its control when the attribute is invalid" do
      room = Room.new.tap(&:validate)
      render_form(room) { |f| f.field(:name) { f.text_field :name } }

      assert_selector "div.gap-2 > label[for=room_name] + input#room_name[aria-invalid=true]"
    end

    test "puts a checkbox before its label, one gap apart" do
      render_form(Room.new) { |f| f.check_box_field :name }

      assert_selector "div.flex.gap-2 > input[type=checkbox] + label"
    end

    test "lists a labelled checkbox per record, sending the checked ones as an array" do
      rooms = [ Room.new(id: 1, name: "A"), Room.new(id: 2, name: "B") ]
      render_form(Session.new) { |f| f.collection_check_boxes(:room_ids, rooms, :id, :name, checked: [ "2" ]) }

      assert_selector "div.flex.gap-2 > input[type=checkbox][name='session[room_ids][]'][value='1']#session_room_ids_1 + label[for=session_room_ids_1]", text: "A"
      assert_selector "input#session_room_ids_2[checked]"
      assert_no_selector "input#session_room_ids_1[checked]"
    end

    test "spaces the fields of the form body" do
      render_form(Room.new) { |f| f.body(columns: 2) { f.field(:name) { f.text_field :name } } }

      assert_selector "div.grid.md\\:grid-cols-2 > div > label[for=room_name]"
    end

    test "shows an attached image above its remove checkbox" do
      speaker = speakers(:speaker)
      speaker.avatar.attach(io: file_fixture("Aotoki.jpg").open, filename: "Aotoki.jpg")
      render_form(speaker) { |f| f.image_field :avatar, variant: :v1 }

      assert_selector "input[type=file]#speaker_avatar"
      assert_selector "img[alt=''][width='270'] + div input[type=checkbox]#speaker_remove_avatar"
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
