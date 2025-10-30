# frozen_string_literal: true

module Types
  class QueryType < Types::BaseObject
    field :node, Types::NodeType, null: true, description: "Fetches an object given its ID." do
      argument :id, ID, required: true, description: "ID of the object."
    end

    def node(id:)
      context.schema.object_from_id(id, context)
    end

    field :nodes, [Types::NodeType, null: true], null: true, description: "Fetches a list of objects given a list of IDs." do
      argument :ids, [ID], required: true, description: "IDs of the objects."
    end

    def nodes(ids:)
      ids.map { |id| context.schema.object_from_id(id, context) }
    end

    def me 
      context[:current_user]
    end

    field :projects, [Types::ProjectType], null: false do 
    argument :page, Integer, required: false, default_value: 1
    argument :per_page, Integer, required: false, default_value: 10
    end

    def projects(page:, per_page:)
      return [] unless context[:current_user]

      projects = Project.accessible_by(context[:current_user])
      projects.page(page).per(per_page)
    end

    # Get a specific project 
    field :project, Types::ProjectType, null: true do 
      argument :id, ID, required: true 
    end

    def project(id:)
      return nil unless context[:current_user]

      project = Project.find(id)
      return nil unless project.owner == context[:current_user] || project.members.include?(context[:current_user])

      project 
    end

    # Get projects owned by current user 
    field :my_projects, [Types::ProjectType], null: false do 
      argument :page, Integer, required: false, default_value: 1
      argument :per_page, Integer, required: false, default_value: 10
    end


    def my_projects(page:, per_page:)
      return [] unless context[:current_user]
      context[:current_user].owned_projects.page(page).per(per_page)
    end


    field :issue, Types::IssueType, null: true do 
      argument :id, ID, required: true 
    end

    def issue(id:)
      return nil unless context[:current_user]

      issue = Issue.find(id)
      return nil unless issue.project.owner == context[:current_user] || issue.project.members.include?(context[:current_user])
      issue 
    end

    
    field :labels, [Types::LabelType], null: false 

    def labels 
      Label.all 
    end

    field :comments, [Types::CommentType], null: false do 
      argument :issue_id, ID, required: true 
      argument :page, Integer, required: false, default_value: 1
      argument :per_page, Integer, required: false, default_value: 10
    end

    def comments(issue_id:, page:, per_page:)
      return [] unless context[:context_user]

      issue = Issue.find(issue_id)

      return [] unless issue.project.owner == context[:current_user] || issue.project.members.include?(context[:current_user])


      issue.comments.recent.page(page).per(per_page)
    end

    # Add root-level fields here.
    # They will be entry points for queries on your schema.

    field :issues, [Types::IssueType], null: false do 
      argument :project_id, ID, required: true 
      argument :search, String, required: false 
      argument :status, String, required: false 
      argument :priority, String, required: false 
      argument :assignee_id, ID, required: false 
      argument :author_id, ID, required: false 
      argument :label_ids, [ID], required: false 
      argument :created_after, GraphQL::Types::ISO8601DateTime, required: false 
      argument :created_before, GraphQL::Types::ISO8601DateTime, required: false 
      argument :updated_after, GraphQL::Types::ISO8601DateTime, required: false 
      argument :updated_before, GraphQL::Types::ISO8601DateTime, required: false 
      argument :sort_by, String, required: false, default_value: 'created_at'
      argument :sort_direction, String, required: false, default_value: 'desc'
      argument :page, Integer, required: false, default_value: 1
      argument :per_page, Integer, required: false, default_value: 10
    end


    def issues(project_id:, search: nil, status: nil, priority: nil, assignee_id: nil, author_id: nil, label_ids: [], created_after: nil,  created_before: nil, updated_after: nil, updated_before: nil, sort_by: 'created_at', sort_direction: 'desc', page:, per_page:)
      return [] unless context[:current_user]

      project = Project.find(project_id)

      unless project.owner == context[:current_user] || project.members.include?(context[:current_user])
        raise GraphQL::ExecutionError, "Not authorized to access this project"
      end

      search_params = {
        search: search,
        status: status,
        priority: priority,
        assignee_id: assignee_id,
        author_id: author_id,
        label_ids: label_ids,
        created_after: created_after,
        created_before: created_before,
        updated_after: updated_after,
        updated_before: updated_before,
        sort_by: sort_by,
        sort_direction: sort_direction.to_sym
      }

      IssueSearchService.new(project, search_params).paginate(page, per_page)
    end

    field :issue_stats, Types::IssueStatsType, null: true do 
      argument :project_id, ID, required: true 
    end

    def issue_stats(project_id:)
      return nil unless context[:current_user]

      project = Project.find(project_id)

      return nil unless project.owner == context[:current_user] || project.members.include?(context[:current_user])
      {
        total: project.issues.count,
        open: project.issues.by_status('open').count,
        in_progress: project.issues.by_status('in_progress').count,
        review: project.issues.by_status('review').count,
        closed: project.issues.by_status('closed').count,
        urgent: project.issues.by_priority('urgent').count,
        high: project.issues.by_priority('high').count,
        medium: project.issues.by_priority('medium').count,
        low: project.issues.by_priority('low').count
      }
    end

  end
end
