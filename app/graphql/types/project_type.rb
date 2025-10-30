module Types 
  class ProjectType < Types::BaseObject 
    field :id, ID, null: false 
    field :name, String, null: false 
    field :description, String, null: false 
    field :owner, Types::UserType, null: false 
    field :members, [Types::UserType], null: false 
    field :member_count, Integer, null: false 
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false 
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false 

    def member_count 
      object.members.count
    end
  end
end