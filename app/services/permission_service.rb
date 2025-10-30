class PermissionService 
  def initialize(user)
    @user = user 
    @project = project 
  end

  def role 
    return 'owner' if @project.owner == @user 
    return 'member' if @project.members.include?(@user)
    'guest'
  end

  def can_read?
    ['owner', 'member'].include?(role)
  end

  def can_create_issues?
    ['owner', 'member'].include?(role)
  end

  def can_update_issues?
    ['owner', 'member'].include?(role)
  end

  def can_delete_issues?
    ['owner', 'member', 'guest'].include?(role)
  end


  def can_create_comments?
    ['owner', 'member'].include?(role)
  end

  def can_manage_members?
    role == 'owner'
  end


  def can_invite_members?
    ['owner', 'member'].include?(role)
  end

  def can_assign_issues?
    ['owner', 'member'].include?(role)
  end


  def can_change_issue_status?
    ['owner', 'member'].include?(role)
  end


  def can_view_all_issues?
    ['owner', 'member'].include?(role)
  end

  def can_view_own_issues?
    ['owner', 'member', 'guest'].include?(role)
  end
end