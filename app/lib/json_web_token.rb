class JsonWebToken 
  SECRET = Rails.application.secret_key_base 
  def self.encode(payload, expo: 24.hours.from_now)
    payload[:exp] = expo.to_i 
    JWT.encode(payload, SECRET)
  end

  def self.decode(token)
    body = JWT.decode(token, SECRET)[0]
    data = HashWithIndifferentAccess.new(body)
    return nil if data[:exp].present? && Time.at(data[:exp]) < Time.now 
    data 
  rescue JWT::DecodeError, JWT::ExpiredSignature 
  end
end