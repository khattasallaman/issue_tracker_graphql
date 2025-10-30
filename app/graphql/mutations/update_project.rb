module Mutations 
  class UpdateProject < BaseMutation 
    argument :id, ID, required: true 
    argument :name, String, required: false 
    argument :description, String, required: false 

    field :project, Types::ProjectType, null: true 
    field :errors, [String], null: false 

    def resolve(id:, name: nil, description: nil)
      ensure_authenticated 
      @project = Project.find(id)
      check_permission(:can_manage_project?)

      if @project.update(name: name, description: description)
        { project: @project, errors: []}
      else
        { project: nil, errors: @project.errors.full_messages }
      end
    end
  end
end 