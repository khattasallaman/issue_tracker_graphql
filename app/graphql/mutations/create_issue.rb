module Mutations 
  class CreateIssue < BaseMutation 
    argument :title, String, required: true 
    argument :description, String, required: false 
    argument :status, String, required: false, default_value: 'open'
    argument :priority, String, required: false, default_value: 'open'
    argument :project_id, ID, required: true 
    argument :assignee_id, ID, required: false 
    argument :label_ids, [ID], required: false 

    field :issue, Types::IssueType, null: true 
    field :errors, [String], null: false 

    def resolve(title:, description: nil, status: "open", priority: "medium", project_id:, assignee_id: nil, label_ids: [])
      ensure_authenticated
      @project = Project.find(project_id)
      check_permission(:can_create_issues?)

      issue = @project.issues.build(
        title: title,
        description: description,
        priority: priority,
        author: context[:current_user]
      )


      if assignee_id 
        assignee = User.find(assignee_id)
        check_permission(:can_assign_issues?) if assignee != context[:current_user]
        issue.assignee = assignee 
      end


      if issue.save 
        if label_ids.any?
          labels = Label.where(id: label_ids)
          issue.labels = labels 
        end

        { issue: issue, errors: [] }
      else
        { issue: nil, errors: issue.errors.full_messages }
      end
    end
  end
end