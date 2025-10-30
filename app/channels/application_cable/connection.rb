module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user 

    def connect 
      token = request.params[:token] || (request.headers["Authorization"]&.split&.last)
      decoded = JsonWebToken.decode(token)
      self.current_user = User.fins_by(id: decoded[:current_user])
      reject_unauthorized_connection unless current_user 
    end
  end
end
