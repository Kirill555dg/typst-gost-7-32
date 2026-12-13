// ГОСТ 7.32-2017, разд. 6. https://online-edu.mirea.ru/mod/resource/view.php?id=823509
#import "structure.typ": app, headings, section-number
#import "notes.typ": eq-number, eq-ref
#import "visuals.typ": visuals

#import "profile.typ": active, profile
#let report(body, style: (:), font: auto, title-page: true) = {
  let cfg = profile(style, if font == auto { (:) } else { (font: font) })
  let font = cfg.font
  let indent = cfg.indent
  // 6.1.1 и 6.3. Скрываем только отпечаток номера. Страница уже входит в счёт.
  set page(paper: "a4", margin: cfg.margins,
    footer: context {
      let n = counter(page).get().first()
      if n != 1 or not title-page {
        set par(first-line-indent: 0pt)
        align(center, text(font: font, size: cfg.size, fill: black, str(n)))
      }
    },
  )
  // 6.1.1. Выбор профиля — 14 пт. Границы строки 0,8 и −0,2 em
  // плюс 0,5 em просвета дают шаг базовых линий 1,5 em.
  // https://typst.app/docs/reference/model/par/#parameters-leading
  set text(lang: "ru", overhang: false, font: font, size: cfg.size, fill: black, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(justify: cfg.justify, first-line-indent: (amount: indent, all: true),
    leading: cfg.leading, spacing: cfg.leading)
  // 6.17.6. Закладки PDF вычисляются отдельно от видимых заголовков.
  set heading(numbering: (..nums) => {
    let parts = nums.pos()
    let prefix = app.get()
    if prefix != none and parts.len() > 1 { parts = (prefix,) + parts.slice(1) }
    parts.map(str).join(".")
  }, supplement: none)
  show heading: it => headings(it, cfg)
  // 6.4.6. Тире для обычных пунктов, цифры со скобкой для счётного ряда.
  set list(marker: [—], indent: indent, body-indent: 0.25em, spacing: cfg.leading)
  set enum(numbering: "1)", indent: indent, body-indent: 0.25em, spacing: cfg.leading)
  // 6.7.4. Ссылка надстрочная, пояснение отделено тонкой линией слева.
  set footnote(numbering: "1")
  set footnote.entry(indent: indent, separator: line(length: 30mm, stroke: 0.5pt))
  show footnote.entry: set text(size: cfg.small)
  show footnote.entry: set par(first-line-indent: 0pt)
  // 6.8.1. Оставляем хотя бы одну свободную строку вокруг выключной формулы.
  show math.equation.where(block: true): set math.equation(numbering: eq-number, number-align: right)
  show math.equation.where(block: true): set block(above: 2em, below: 2em)
  // 6.1.1. Обычный инлайновый raw не должен уменьшать размер ниже 12 пт.
  set raw(theme: if cfg.highlight { auto } else { none })
  show raw: set text(size: cfg.code-size, font: cfg.code-font, fill: black)
  show raw.line: set text(size: cfg.code-size, font: cfg.code-font)
  // Только явное переполнение страницы. Помещение в узкой колонке
  // или таблице дополнительно контролируют по координатам в PDF.
  show raw.where(block: false): it => context {
    let width = page.width - cfg.margins.left - cfg.margins.right
    for part in it.text.split(regex("\\s+")) {
      assert(measure(text(size: cfg.code-size, font: cfg.code-font, part)).width <= width + 0.1pt,
        message: "Токен кода шире полосы набора. Сократите его или перенесите в листинг.")
    }
    it
  }
  show raw.where(block: true): it => layout(area => {
    show raw.line: row => context {
      let w = measure(row.body).width
      assert(w <= area.width + 0.1pt,
        message: "Строка кода " + str(row.number) + " шире блока. Перенесите её в исходнике.")
      row
    }
    it
  })
  show link: set text(fill: black)
  show ref.where(form: "normal"): it => context {
    let dst = it.element
    if dst != none and dst.func() == heading {
      link(dst.location(), section-number(dst))
    } else if dst != none and dst.func() == math.equation {
      link(dst.location(), eq-ref(dst.location()))
    } else { it }
  }
  show: visuals.with(cfg: cfg)
  active.update(cfg)
  body
}
