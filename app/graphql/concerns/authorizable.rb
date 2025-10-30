module Authorizable 
  extend ActiveSupport::Concern 

  private 

  def check_permission(permission)
    return true if permission_service.send(permission)

    raise GraphQL::ExecutionError, "Insufficient permissions. Required: #{permission}"
  end

  def permission_service 
    @permission_service ||= PermissionService.new(context[:current_user])
  end

  def ensure_project_access 
    @project = Project.find(params[:project_id])
    raise GraphQL::ExecutionError, "Project not found" unless @project 

    # Check if user has any access to the project 
    unless @project.owner == context[:current_user] || @project.members.include?(context[:current_user])
      raise GraphQL::ExecutionError, "Not authorized to access this project"
    end
  end

  def ensure_authenticated 
    raise GraphQL::ExecutionError, "Not authenticated" unless context[:current_user]
  end
end