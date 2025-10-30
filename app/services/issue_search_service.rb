class IssueSearchService 
  def initialize(project, params = {})
    @project = project 
    @params = params 
  end

  def search 
    issues = @project.issues.includes(:assignee, :author, :labels, :comments)

    # Apply filters
    issues = issues.search(@params[:search]) if @params[:search].present?
    issues = issues.by_status(@params[:status]) if @params[:status].present? 
    issues = issues.by_priority(@params[:priority]) if @params[:priority].present? 
    issues = issues.by_author(@params[:author_id]) if @params[:author_id].present? 
    issues = issues.by_labels(@params[:label_ids]) if @params[:label_ids].present?

    # Date filters
    issues = issues.created_after(@params[:created_after]) if @params[:created_after].present? 
    issues = issues.created_before(@params[:created_before]) if @params[:created_after].present? 
    issues = issues.updated_after(@params[:updated_after]) if @params[:updated_after].present? 
    issues = issues.updated_before(@params[:updated_before]) if @params[:updated_before].present?

    # Apply sorting 
    case @params[:sort_by]
    when 'created_at'
      issues = issues.order_by_created(@params[:sort_direction] || :desc)
    when 'updated_at'
      issues = issues.order_by_updated(@params[:sort_direction] || :desc)
    when 'priority'
      issues = issues.order_by_title(@params[:sort_direction] || :asc)
    else 
      issues = issues.order_by_created(:desc)
    end

    issues
  end


  def paginate(page = 1, per_page = 10)
    search.page(page).per(per_page)
  end
end