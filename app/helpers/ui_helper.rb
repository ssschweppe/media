module UiHelper
  SECTIONS = {
    "chto-by-my-vykinuli" => [ "Что бы мы выкинули", "Strike" ],
    "skolko-stoilo-by" => [ "Сколько стоило бы", "Hours" ],
    "goszakaz-pod-lupoj" => [ "Госзаказ под лупой", "Lens" ],
    "vnutri-produkta" => [ "Внутри продукта", "Layers" ],
    "testy" => [ "Тесты", "Quiz" ]
  }.freeze

  # Иконки дизайн-системы v2 (страница «дизайн-система v2», icon v2/*): сетка 20, линия 2.
  # Рисуем inline, чтобы цвет брался из currentColor и менялся на hover вместе с текстом.
  ICONS = {
    "arrow-up-right" => "M6 14L14 6M14 13V6H7",
    "arrow-down" => "M10 3V17M15.5 11.5L10 17L4.5 11.5",
    "arrow-up" => "M10 17V3M4.5 8.5L10 3L15.5 8.5",
    "chevron-down" => "M5 8L10 13L15 8",
    "search" => "M13 13L17 17M14.5 9A5.5 5.5 0 1 1 3.5 9A5.5 5.5 0 0 1 14.5 9Z",
    "plus" => "M10 4V16M4 10H16",
    "minus" => "M4 10H16",
    "close" => "M5 5L15 15M15 5L5 15",
    "check" => "M4.5 10.5L8 14L15.5 6",
    "external" => "M15 11V16H4V5H9M12 4H16V8M16 4L9 11",
    "bookmark" => "M5.5 3H14.5V17L10 13.5L5.5 17Z"
  }.freeze

  # Крупные иконки v2 со своей сеткой: icon v2/arrow-up-right-64 (сетка 64, линия 4).
  LARGE_ICONS = {
    "arrow-up-right-64" => [ "M18 46L46 18M46 42V18H22", 64, 4 ]
  }.freeze

  def icon(name, label: nil, size: nil)
    path, grid, stroke = LARGE_ICONS.fetch(name.to_s) { [ ICONS.fetch(name.to_s), 20, 2 ] }
    tag.svg(tag.path(d: path),
            class: class_names("tk-icon", "tk-icon--#{size}" => size),
            viewBox: "0 0 #{grid} #{grid}", fill: "none", stroke: "currentColor", "stroke-width": stroke,
            "stroke-linecap": "round", "stroke-linejoin": "round",
            role: (label ? "img" : nil), "aria-label": label, "aria-hidden": (label ? nil : "true"))
  end

  # Подпись из нескольких частей без точек-разделителей: части разводит отступ (.tk-meta в v5.css).
  def meta(*parts)
    tag.span(safe_join(parts.compact_blank.map { |part| tag.span(part) }), class: "tk-meta")
  end

  # Счётчик рядом с подписью: «Все материалы 47», число серым.
  def count_badge(count)
    tag.span(count, class: "tk-num")
  end

  def ui(name, **locals)
    render "ui/#{name}", locals
  end

  def material_image(post)
    illustration material_image_name(post)
  end

  def material_image_name(post)
    special = { "glossary" => "IllustrationCoverNodes", "backups" => "IllustrationCoverShield", "security" => "Security", "app-server" => "AppServer", "monthly" => "Monthly", "server-zero" => "ServerZero" }
    special.fetch(post.slug) { cover_image_name(post.rubric.slug, card: true) }
  end

  def cover_image(slug, card: false)
    illustration cover_image_name(slug, card: card)
  end

  def cover_image_name(slug, card: false)
    name = SECTIONS.fetch(slug, [ nil, "Lens" ]).last
    "imgIllustrationCover#{name}#{1 if card}"
  end

  # Иллюстрация карточки inline: каждый цвет получает data-f/data-s с hex,
  # а CSS подменяет его переменной --c-<hex>. На hover карточки цвета фона
  # «до» и «после» меняются местами, и картинка не сливается с новым фоном.
  ILLUSTRATION_COLORS = { "white" => "ffffff", "black" => "000000" }.freeze

  def illustration(name)
    @illustration_seq = (@illustration_seq || 0) + 1
    svg = illustration_source(name).gsub(/\b(id="|url\(#|href="#)([^")]+)/) { "#{$1}#{$2}-#{@illustration_seq}" }
    svg.sub("<svg ", '<svg class="tk-ill" aria-hidden="true" ').html_safe
  end

  def illustration_source(name)
    @@illustrations ||= {}
    @@illustrations[name] ||= begin
      raw = Rails.root.join("app/assets/images/ui/#{name}.svg").read
      raw.sub(/\A<\?xml[^>]*>\s*/, "").sub('preserveAspectRatio="none"', 'preserveAspectRatio="xMidYMid meet"')
         .gsub(/\b(fill|stroke)="(#[0-9a-fA-F]{6}|white|black)"/) do
           hex = ILLUSTRATION_COLORS.fetch($2, $2.delete("#").downcase)
           %(#{$1}="#{$2}" data-#{$1[0]}="#{hex}")
         end
    end
  end
end
