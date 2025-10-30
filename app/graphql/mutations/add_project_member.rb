module Mutations 
  class AddProjectMember < BaseMutation 
    argument :project_id, ID, required: true 
    argument :user_id, ID, required: true 
    argument :role, String, required: false, default_value: 'member'


    field :project_member, Types::ProjectMemberType, null: true 
    field :errors, [String], null: false 


    def resolve(project_id:, user_id:, role: 'member')
      ensure_authenticated 
      @project = Project.find(project_id)
      check_permission(:can_invite_members?)


      user = User.find(user_id)

      # Check if user is already a member 
      if @project.members.include?(user)
        return { project_member: nil, errors: ["User is already a member of the project"] }
      end


      project_member = @project.project_members.build(user: user, role: role)


      if project_member.save
        { project_member: project_member, errors: [] }
      else 
        { project_member: nil, errors: project_member.errors.full_messages }
      end
    end
  end
end