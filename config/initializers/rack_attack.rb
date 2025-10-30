class Rack::Attack 
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new 

  throttle("graphql/auth", limit:5, period: 60) do |req| 
    next unless req.path == "/graphql" && req.post?
    # if req.path == "/graphql" && req.post?
      # crude: detect login/signup by body 
    body = req.env["rack.input"]&.read&.dup || ""
    req.env["rack.input"].rewind if req.env["rack.input"]
    (body.include?("login") || body.include?("signup")) ? req.ip : nil 
    # end
  end

  def self.throttled_response = lambda do |_env|
    [429, { "Content-Type" => "application/json" }, [{ error: "Rate limit exceeded" }.to_json ]]
    
  end
end