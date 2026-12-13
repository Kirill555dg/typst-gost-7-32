// ГОСТ 7.32-2017, разд. 6. https://online-edu.mirea.ru/mod/resource/view.php?id=823509
#import "structure.typ": app, indent, headings, section-number
#import "notes.typ": eq-number, eq-ref
#import "visuals.typ": visuals

#let report(body, font: "Times New Roman", title-page: true) = {
  // 6.1.1 и 6.3. Скрываем только отпечаток номера. Страница уже входит в счёт.
  set page(paper: "a4", margin: (left: 30mm, right: 15mm, y: 20mm),
    footer: context {
      let n = counter(page).get().first()
      if n != 1 or not title-page {
        set par(first-line-indent: 0pt)
        align(center, text(font: font, size: 14pt, fill: black, str(n)))
      }
    },
  )
  // 6.1.1. Выбор профиля — 14 пт. Границы строки 0,8 и −0,2 em
  // плюс 0,5 em просвета дают шаг базовых линий 1,5 em.
  // https://typst.app/docs/reference/model/par/#parameters-leading
  set text(lang: "ru", overhang: false, font: font, size: 14pt, fill: black, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(justify: true, first-line-indent: (amount: indent, all: true),
    leading: 0.5em, spacing: 0.5em)
  // 6.17.6. Закладки PDF вычисляются отдельно от видимых заголовков.
  set heading(numbering: (..nums) => {
    let parts = nums.pos()
    let prefix = app.get()
    if prefix != none and parts.len() > 1 { parts = (prefix,) + parts.slice(1) }
    parts.map(str).join(".")
  }, supplement: none)
  show heading: headings
  // 6.4.6. Тире для обычных пунктов, цифры со скобкой для счётного ряда.
  set list(marker: [—], indent: indent, body-indent: 0.25em, spacing: 0.5em)
  set enum(numbering: "1)", indent: indent, body-indent: 0.25em, spacing: 0.5em)
  // 6.7.4. Ссылка надстрочная, пояснение отделено тонкой линией слева.
  set footnote(numbering: "1")
  set footnote.entry(indent: indent, separator: line(length: 30mm, stroke: 0.5pt))
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  // 6.8.1. Оставляем хотя бы одну свободную строку вокруг выключной формулы.
  show math.equation.where(block: true): set math.equation(numbering: eq-number, number-align: right)
  show math.equation.where(block: true): set block(above: 2em, below: 2em)
  // 6.1.1. Обычный инлайновый raw не должен уменьшать размер ниже 12 пт.
  set raw(theme: none)
  show raw: set text(size: 12pt, fill: black)
  show link: set text(fill: black)
  show ref.where(form: "normal"): it => context {
    let dst = it.element
    if dst != none and dst.func() == heading {
      link(dst.location(), section-number(dst))
    } else if dst != none and dst.func() == math.equation {
      link(dst.location(), eq-ref(dst.location()))
    } else { it }
  }
  show: visuals
  body
}
