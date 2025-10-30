module Mutations 
  class UpdateIssue < BaseMutation 
    argument :id, ID, required: true 
    argument :title, String, required: false 
    argument :description, String, required: false 
    argument :status, String, required: false 
    argument :priority, String, required: false 
    argument :assignee_id, ID, required: false 
    argument :label_ids, [ID], required: false 


    field :issue, Types::IssueType, null: true 
    field :errors, [String], null: false 


    def resolve(id:, title: nil, description: nil, status: nil, priority: nil, assignee_id: nil, label_ids: nil)
      ensure_authenticated
      @issue = Issue.find(id)
      @project = @issue.project 

      check_permission(:can_update_issues?)


      # Check specific permissions for status changes 
      if status && status != @issue.status 
        check_permission(:can_change_issue_status?)
      end

      # Check specific permissions for assignment changes 
      if assignee_id && assignee_id != @issue.assignee_id 
        check_permission(:can_assign_issues?)
      end

      update_params = {}
      update_params[:title] = title if title 
      update_params[:description] = description if description 
      update_params[:status] = status if status 
      update_params[:priority] = priority if priority 


      if assignee_id 
        assignee = User.find(assignee_id)
        update_params[:assignee] = assignee 
      end


      if @issue.update(update_params)
        if label_ids 
          labels = Label.where(id: label_ids)
          @issue.labels = labels 
        end

        IssueTrackerGraphqlSchema.subscriptions.trigger(
          "issueUpdated",
          { project_id: @issue.project_id },
          @issue 
        )
        { issue: @issue, errors: [] }
      else 
        { issue: nil, errors: @issue.errors.full_messages }
      end
    end
  end
end