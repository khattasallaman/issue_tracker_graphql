class User < ApplicationRecord
  has_secure_password 

  has_many :owned_projects, class_name: 'Project', foreign_key: 'owner_id', dependent: :destroy 
  has_many :project_members, dependent: :destroy 
  has_many :projects, through: :project_members 
  has_many :assigned_issues, class_name: 'Issue', foreign_key: 'assignee_id', dependent: :nullify 
  has_many :authored_issues, class_name: 'Issue', foreign_key: 'author_id', dependent: :nullify 

  validates :email, presence: true, length: { minimum: 2, maximum: 50 }
  validates :email, presence: true, uniqueness: true
  validates :password, length: { minimum: 6 }, on: :create 
end
