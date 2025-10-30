class HardeningIndexesAndFks < ActiveRecord::Migration[7.2]
  def up
    # Users
    add_index :users, "LOWER(email)", unique: true, name: "index_users_on_lower_email" unless index_exists?(:users, "LOWER(email)", name: "index_users_on_lower_email")

    # Projects
    add_foreign_key :projects, :users, column: :owner_id unless foreign_key_exists?(:projects, :users, column: :owner_id)

    # Project members
    add_index :project_members, [:project_id, :user_id], unique: true unless index_exists?(:project_members, [:project_id, :user_id])
    add_foreign_key :project_members, :projects unless foreign_key_exists?(:project_members, :projects)
    add_foreign_key :project_members, :users unless foreign_key_exists?(:project_members, :users)

    # Issues
    add_foreign_key :issues, :projects unless foreign_key_exists?(:issues, :projects)
    add_foreign_key :issues, :users, column: :assignee_id unless foreign_key_exists?(:issues, :users, column: :assignee_id)
    add_foreign_key :issues, :users, column: :author_id   unless foreign_key_exists?(:issues, :users, column: :author_id)

    # Labels
    add_index :labels, :name, unique: true unless index_exists?(:labels, :name, unique: true)

    # Issue labels
    add_index :issue_labels, [:issue_id, :label_id], unique: true unless index_exists?(:issue_labels, [:issue_id, :label_id])
    add_foreign_key :issue_labels, :issues unless foreign_key_exists?(:issue_labels, :issues)
    add_foreign_key :issue_labels, :labels unless foreign_key_exists?(:issue_labels, :labels)

    # Comments
    add_foreign_key :comments, :issues unless foreign_key_exists?(:comments, :issues)
    add_foreign_key :comments, :users, column: :author_id unless foreign_key_exists?(:comments, :users, column: :author_id)
  end

  def down
    remove_foreign_key :comments, column: :author_id if foreign_key_exists?(:comments, :users, column: :author_id)
    remove_foreign_key :comments, :issues            if foreign_key_exists?(:comments, :issues)

    remove_foreign_key :issue_labels, :labels        if foreign_key_exists?(:issue_labels, :labels)
    remove_foreign_key :issue_labels, :issues        if foreign_key_exists?(:issue_labels, :issues)
    remove_index :issue_labels, [:issue_id, :label_id] if index_exists?(:issue_labels, [:issue_id, :label_id])

    remove_index :labels, :name if index_exists?(:labels, :name, unique: true)

    remove_foreign_key :issues, column: :author_id   if foreign_key_exists?(:issues, :users, column: :author_id)
    remove_foreign_key :issues, column: :assignee_id if foreign_key_exists?(:issues, :users, column: :assignee_id)
    remove_foreign_key :issues, :projects            if foreign_key_exists?(:issues, :projects)

    remove_foreign_key :project_members, :users      if foreign_key_exists?(:project_members, :users)
    remove_foreign_key :project_members, :projects   if foreign_key_exists?(:project_members, :projects)
    remove_index :project_members, [:project_id, :user_id] if index_exists?(:project_members, [:project_id, :user_id])

    remove_foreign_key :projects, column: :owner_id  if foreign_key_exists?(:projects, :users, column: :owner_id)
    remove_index :users, name: "index_users_on_lower_email" if index_exists?(:users, "LOWER(email)", name: "index_users_on_lower_email")
  end
end