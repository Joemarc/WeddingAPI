# frozen_string_literal: true

module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      token = request.params[:token] || extract_token_from_header

      if token.present?
        user = User.find_by_jwt(token)
        return user if user
      end

      reject_unauthorized_connection
    end

    def extract_token_from_header
      auth_header = request.headers["Authorization"]
      return nil unless auth_header

      auth_header.split(" ").last
    end
  end
end
