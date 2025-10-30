module Mutations 
  class CreateComment < BaseMutation 
    argument :content, String, required: true 
    argument :issue_id, ID, required: true 

    field :comment, Types::CommentType, null: true 
    field :errors, [String], null: false 


    def resolve(content:, issue_id:)
      return { comment: nil, errors: ["Not authenticated"]} unless context[:current_user]

      issue = Issue.find(issue_id)
      return { comment: nil, errors: ["Not authorized"] } unless issue.project.owner == context[:current_user] || issue.project.members.include?(context[:current_user])

      comment = issue.comments.build(
        content: content,
        author: context[:current_user]
      )

      if comment.save 
        IssueTrackerGraphqlSchema.subscriptions.trigger(
          "commentAdded",
          { issue_id: issue_id },
          comment
        )
        { comment: comment, errors: [] }
      else
        { comment: nil, errors: comment.errors.full_messages}
      end
    end
  end
end