# frozen_string_literal: true

module Templates
  # @display theme front
  # A page about one person: the picture beside the name as the h1, the title and the description;
  # then the sessions they give, on the band across the page under their own title.
  #
  # - Level: Template
  # - Used in: app/views/speakers/show.html.erb
  class ProfileComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A speaker with one session in the agenda and one not yet in a slot.
    def default
      speaker = with_image(Speaker.new(name: "範例講者", slug: "sample-speaker", title: "Riot games Art Direction Manager"), :avatar)
      day = Day.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      slots = [ day.slots.build(starts_at: "09:30", ends_at: "10:30"), Slot.new ]
      slots.each { it.build_session(subject: "《紀念碑谷 3》：鑑往創新，打造現代續作").speakers << speaker }
      render_with_template(locals: { speaker:, slots: })
    end
  end
end
