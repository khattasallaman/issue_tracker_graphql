module Types 
  class IssueType < Types::BaseObject 
    field :id, ID, null: false 
    field :title, String, null: false 
    field :description, String, null: false 
    field :status, String, null: false 
    field :priority, String, null: false 
    field :project, Types::ProjectType, null: false 
    field :assignee, Types::UserType, null: true 
    field :author, Types::UserType, null: false 
    field :labels, [Types::LabelType], null: true 
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false 
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false 


    # Computed fields 
    field :open, Boolean, null: false 
    field :closed, Boolean, null: false 
    field :assigned, Boolean, null: false 


    def open 
      object.open?
    end

    def closed 
      object.closed?
    end

    def assigned 
      object.assigned?
    end

    field :comments, [Types::CommentType], null: true do 
      argument :page, Integer, required: false, default_value: 1
      argument :per_page, Integer, required: false, default_value: 10
    end

    def comments(page:, per_page:)
      object.comments.recent.page(page).per(per_page)
    end
  end
end 