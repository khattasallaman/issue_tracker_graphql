# frozen_string_literal: true

module Types
  class MutationType < Types::BaseObject
    field :signup, mutation: Mutations::Signup
    field :login, mutation: Mutations::Login 
    field :create_project, mutation: Mutations::CreateProject 
    field :update_project, mutation: Mutations::UpdateProject 
    field :delete_project, mutation: Mutations::DeleteProject 
    field :add_project_member, mutation: Mutations::AddProjectMember 
    field :create_issue, mutation: Mutations::CreateIssue 
    field :update_issue, mutation: Mutations::UpdateIssue 
    field :create_comment, mutation: Mutations::CreateComment 
  end
end
