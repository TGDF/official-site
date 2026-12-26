# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme front
  # A page about one person under its Hero: the picture beside the name as the h1, the title and the description;
  # then the sessions they give, on the strip across the page under their own title.
  #
  # - Level: Template
  # - Used in: app/views/speakers/show.html.erb
  class ProfileComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A speaker with one session in the agenda and one not yet in a slot.
    def default
      speaker = with_image(Speaker.new(name: "範例講者", slug: "sample-speaker", title: "Riot games Art Direction Manager"), :avatar)
      day = Day.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      sessions = [ day.slots.build(starts_at: "09:30", ends_at: "10:30").build_session(subject: "《紀念碑谷 3》：鑑往創新，打造現代續作", language: "EN", translated_language: "ZH", translated_type: "subtitle"),
                   Session.new(subject: "跨文化團隊的美術方向", language: "ZH") ]
      sessions.each { it.description = "<p>從原作到續作的設計取捨。</p>" }
      render_with_template(locals: { speaker:, sessions: })
    end
  end
end
