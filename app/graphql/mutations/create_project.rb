module Mutations 
  class CreateProject < BaseMutation 
    argument :name, String, required: true 
    argument :description, String, required: true 

    field :project, Types::ProjectType, null: true 
    field :errors, [String], null: false 


    def resolve(name:, description: nil)
      # return { project: nil, errors: ["Not authenticated"]} unless context[:current_user]

      # project = context[:current_user].owned_projects.build(name: name, description: description, owner: context[:current_user])
      ensure_authenticated 
      project = Project.new(
        name: name,
        description: description,
        owner: context[:current_user]
      )
    


      if project.save 
        project.project_members.create!(user: context[:current_user], role: 'owner')
        { project: project, errors: [] }
      else 
        { project: nil, errors: project.errors.full_messages }
      end
      end
    end
end