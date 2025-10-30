module Mutations 
  class DeleteProject < BaseMutation 
    include Authorizable
    argument :id, ID, required: true 

    field :success, Boolean, null: false 
    field :errors, [String], null: false 

    def resolve(id:)
    ensure_authenticated 
    @project = Project.find(id)
    check_permission(:can_manage_project?)

    if @project.destroy 
      { success: true, errors: [] }
    else 
      { success: false, errors: @project.errors.full_messages }
    end
  end
  end
end