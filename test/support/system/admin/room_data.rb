# frozen_string_literal: true

module System
  module Admin
    module RoomData
      def create_rooms
        Room.create!(name: "R101", order: 1)
        Room.create!(name: "R102", order: 2)
      end
    end
  end
end
