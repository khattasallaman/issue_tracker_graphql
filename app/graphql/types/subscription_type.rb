module Types 
  class SubscriptionType < Types::BaseObject 
    field :issue_created, Types::IssueType, null: false do 
      argument :project_id, ID, required: true 
    end

    def issue_created(project_id:)
      # Authorization happens in trigger context; leave resolver minimal
    end

    field :issue_updated, Types::IssueType, null: false do
      argument :project_id, ID, required: true 
    end

    def issue_updated(project_id:); end 

    field :comment_added, Types::CommentType, null: false do
      argument :issue_id, ID, required: true 
    end

    def comment_added(issue_id:); end 
  end
end