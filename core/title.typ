// ГОСТ 7.32-2017, 5.1–5.2, 6.10–6.11. Ссылки ведут к листам PDF издания.
// https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=7
#let (research-title, contributors) = {
  let required(x, field) = {
    assert(x != none and x != "" and x != [], message: "Нет данных для поля " + field)
    x
  }

  // 6.10.1 и 6.11. Оставляем свободное место под собственноручную подпись.
  let line-field = box(width: 100%, move(dy: -0.15em, line(length: 100%, stroke: 0.5pt)))
  let signature(person, parts: false) = {
    let affiliation = person.at("organization", default: none)
    grid(
      columns: (46%, 1fr, 34%), column-gutter: 3mm, align: left + bottom,
      [#required(person.position, "position")#if affiliation != none [, #affiliation]],
      line-field,
      [#required(person.name, "name")#if parts [ (#required(person.parts, "parts"))]],
    )
  }
  let signers(entries, parts: false) = {
    for (i, person) in entries.enumerate() {
      if i > 0 { v(1em) }
      block(width: 100%, breakable: false, spacing: 0pt, signature(person, parts: parts))
    }
  }

  // 6.11. Порядок должностей и разделы определяет автор.
  // https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=17
  let names(entries) = {
    assert(entries.len() >= 2, message: "Единственного исполнителя укажите на титуле (5.2.2)")
    set par(first-line-indent: 0pt, justify: false)
    signers(entries, parts: true)
  }

  let stamp(caption, person) = {
    stack(dir: ttb, spacing: 0pt,
      caption,
      required(person.position, "position"),
      grid(columns: (1fr, 54%), column-gutter: 2mm, align: left + bottom,
        line-field, required(person.name, "name")),
      required(person.date, "date"),
    )
  }

  // Не даём разорвать лист внутри реквизитов. Высота ограничена полями
  // вызывающего профиля. При нехватке места автор сам выбирает перенос подписей.
  let sheet(top, middle: none, bottom: none) = layout(area => {
    let height = measure(top, width: area.width).height
    if middle != none { height += measure(middle, width: area.width).height }
    if bottom != none { height += measure(bottom, width: area.width).height }
    assert(height <= area.height, message: "Титул не помещается. Проверьте реквизиты и continuation.")
    block(width: 100%, height: 100%, breakable: false, spacing: 0pt, {
      top
      if middle != none {
        v(1fr)
        middle
      }
      if bottom != none {
        v(1fr)
        bottom
      }
    })
  })

  // 6.10.1. Только профиль НИР. Цифры, должности и основания не подставляем.
  // https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=16
  let build(
    ministry: none, organization: none, short: none,
    udc: none, work-id: none, report-id: none,
    agreement: none, approval: none,
    title: none, study: none, stage: none, program: none, book: none,
    leaders: (), continuation: (), city: none, year: none,
  ) = {
    assert(leaders.len() + continuation.len() > 0, message: "Укажите руководителя НИР")
    assert(book == none or (type(book) == int and book > 0), message: "Номер книги должен быть положительным")
    assert(stage == none or (type(stage) == int and stage > 0), message: "Номер этапа должен быть положительным")
    let more = continuation.len() > 0
    // Продолжение относится к титулу. Сохраняем номер в счёте (6.3.2).
    set page(footer: none) if more
    // Сумма верхней и нижней частей строки составляет 1 em.
    // Вне титула наследуется междустрочный интервал отчёта.
    set text(weight: "regular", hyphenate: false, top-edge: 0.8em, bottom-edge: -0.2em)
    set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt, justify: false)
    set align(left)
    set block(spacing: 0pt)
    let top = {
      align(center)[
        #required(ministry, "ministry") \
        #upper(required(organization, "organization")) \
        (#upper(required(short, "short")))
      ]
      v(2em)
      block[
        УДК #required(udc, "udc") \
        Рег. № НИОКТР #required(work-id, "work-id") \
        Рег. № ИКРБС #required(report-id, "report-id")
      ]
      v(2em)
      grid(columns: (1fr, 1fr), column-gutter: 8mm, align: top + left,
        stamp([СОГЛАСОВАНО], required(agreement, "agreement")),
        stamp([УТВЕРЖДАЮ], required(approval, "approval")),
      )
      v(2em)
      align(center)[
        ОТЧЕТ \
        О НАУЧНО-ИССЛЕДОВАТЕЛЬСКОЙ РАБОТЕ \
        #if study != none and study != title [#study \ по теме: \ ]
        #upper(required(title, "title")) \
        #if stage == none [(заключительный)] else [(промежуточный, этап #stage)] \
        #required(program, "program")#if book != none [\ Книга #book]
      ]
    }
    let bottom = {
      align(center)[#required(city, "city") #required(year, "year")]
      if more { align(right)[Продолжение на следующем листе] }
    }
    sheet(top, middle: if leaders.len() > 0 { signers(leaders) }, bottom: bottom)
    if more {
      pagebreak()
      sheet({
        align(right)[Продолжение титульного листа]
        v(2em)
        signers(continuation)
      })
    }
  }
  (build, names)
}
