# Мини-приложение живёт на другом адресе, поэтому браузеру нужно разрешение (CORS).
# Разрешено только чтение и только /api. Адрес выложенного мини-приложения
# задаётся переменной MINIAPP_ORIGINS (несколько — через запятую)
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("MINIAPP_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173").split(",")

    resource "/api/*", headers: :any, methods: [ :get, :head, :options ]
  end
end
