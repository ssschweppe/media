module AccountHelper
  def available_nickname(name)
    suffix = 2
    suffix += 1 while User.exists?(nickname_key: "#{name.first(24)}#{suffix}".downcase)
    "#{name.first(24)}#{suffix}"
  end
end
