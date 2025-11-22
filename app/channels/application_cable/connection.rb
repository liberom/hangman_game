module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      if (user = User.find_by(id: session['warden.user.user.key']&.first))
        user
      else
        reject_unauthorized_connection
      end
    end

    def session
      @session ||= env['rack.session']
    end
  end
end
