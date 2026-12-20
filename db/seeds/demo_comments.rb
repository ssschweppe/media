# Локальная демонстрация. Отдельный запуск через bin/rails runner db/seeds/demo_comments.rb.
raise "Демо-комментарии разрешены только локально" unless Rails.env.development? || Rails.env.test?

threads = {
  "construction" => [
    [ "Лена Орлова", "Если убрать калькулятор, как собирать заявки с примерным бюджетом?",
      [ "Олег Миронов", "Мы оставили поле для площади и три варианта отделки. Этого хватает, чтобы менеджер назвал вилку по телефону." ],
      [ "Лена Орлова", "Спасибо! Попробую сначала на одной услуге." ] ],
    [ "Илья Соколов", "Я бы оставил фильтр по площади в каталоге домов. На просмотре с телефона он выручает." ]
  ],
  "slova-app" => [
    [ "Вера Савина", "Можно проверить идею на одном наборе слов и без личного кабинета?",
      [ "Илья Соколов", "Да, если хранить прогресс на устройстве. Только предупредите, что при удалении приложения он пропадёт." ] ]
  ],
  "museum-contract" => [
    [ "Олег Миронов", "Как понять, входит ли оцифровка экспонатов в стоимость сайта?",
      [ "Вера Савина", "Смотрю перечень работ в приложении к контракту. Съёмка, обработка и загрузка карточек часто идут отдельными строками." ] ]
  ],
  "shop-inside" => [
    [ "Илья Соколов", "У нас товар одновременно покупают на сайте и в магазине. Как часто обновлять остатки?",
      [ "Лена Орлова", "Мы резервируем товар при оформлении заказа. Для последних экземпляров ещё раз запрашиваем остаток перед оплатой." ] ],
    [ "Вера Савина", "После запуска нам пришлось отдельно оплачивать уведомления о заказах. Теперь всегда спрашиваю про ежемесячные расходы." ]
  ],
  "ugadaj-7-zakazov" => [
    [ "Вера Савина", "Угадала четыре из семи. Больше всего удивила разница между ценой разработки и поддержкой.",
      [ "Олег Миронов", "Я тоже недооценил поддержку. Теперь в смете сразу ищу срок обслуживания." ] ]
  ]
}

ApplicationRecord.transaction do
  authors = {}
  threads.each do |slug, groups|
    post = Post.published.materials.find_by(slug: slug)
    next unless post

    groups.each do |name, body, *replies|
      parent = nil
      [[name, body], *replies].each do |nickname, text|
        author = authors[nickname] ||= begin
          email = "demo-comment-#{Digest::SHA256.hexdigest(nickname).first(12)}@example.invalid"
          account = User.find_or_initialize_by(email: email)
          if account.new_record?
            display = nickname
            display = "#{nickname} (демо)" if User.exists?(nickname_key: display.downcase)
            account.assign_attributes(nickname: display, nickname_key: display.downcase,
                                      role: "user", locked_at: Time.current, bio: "Демонстрационный профиль")
            # Не создаём пароль. Профиль закрыт для входа.
            account.save!(validate: false)
          end
          raise "Конфликт с существующим профилем" unless account.locked_at && account.encrypted_password.blank? &&
            account.role == "user" && account.bio == "Демонстрационный профиль"

          account
        end
        comment = post.comments.find_or_create_by!(user: author, parent: parent, body: text)
        parent ||= comment
      end
    end
  end
end
