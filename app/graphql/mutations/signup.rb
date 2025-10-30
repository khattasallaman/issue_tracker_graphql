module Mutations 
  class Signup < BaseMutation 
    argument :name, String, required: true 
    argument :email, String, required: true 
    argument :password, String, required: true 


    field :user, Types::UserType, null: true 
    field :token, String, null: true 
    field :errors, [String], null: false 


    def resolve(name:, email:, password:)
      user = User.new(name: name, email: email, password: password)
      if user.save 
        token = JsonWebToken.encode({user_id: user.id, })
        { user:, token:, errors: []}
      else 
        { user: nil, token: nil, errors: user.errors.full_messages }
      end
    end
  end
end