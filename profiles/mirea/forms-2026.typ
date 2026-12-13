// Внутренний модуль бланков РТУ МИРЭА по приказу от 05.10.2026 № 2691.
// Приложения 1 и 2, с. 11–12. https://www.mirea.ru/docs/713303/
#let form(topic, kind, subject, author, group, reviewer, unit, emblem, sample, render) = {
  import "university.typ": university
  import "iit.typ": iit
  let unit = if unit == auto { iit } else { unit }
  assert(kind in ("work", "project"), message: "Вид курсовой — work или project.")
  for value in (topic, subject, author, group, reviewer, unit.institute, unit.department) {
    assert(value != none and value != [] and (type(value) != str or value.trim() != ""),
      message: "Укажите тему, дисциплину, студента, группу, руководителя, институт и кафедру.")
  }
  assert(type(emblem) == bytes or (sample and emblem == none),
    message: "Для бланка нужен герб РТУ МИРЭА. Передайте read(путь, encoding: none).")
  let project = kind == "project"
  let genitive = if project { "курсового проекта" } else { "курсовой работы" }

  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt, justify: false)
  set text(size: 12pt, top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: false)
  set block(spacing: 0pt)
  set align(left)
  // Координаты бланка в пунктах от верха листа A4. По горизонтали
  // приводим ширину исходной формы к полосе набора без смены полей.
  layout(area => {
    let x(value) = (value - 85.1) / 482 * area.width
    let at(x1, y, body) = place(top + left, dx: x(x1), dy: y * 1pt - 20mm, body)
    let rule(x1, y, x2) = at(x1, y, line(length: x(x2) - x(x1), stroke: 0.5pt))
    let field(y, body, x1: 85.1, x2: 567.1, size: 12pt, side: center,
      lines: 1, leading: 0pt, bottom: false, name: "реквизиты") = {
      let frame = block(width: x(x2) - x(x1), breakable: false, {
        set par(leading: leading)
        align(side, text(size: size, body))
      })
      let height = measure(frame).height
      assert(height <= lines * size + (lines - 1) * leading + 0.1pt,
        message: "Не помещается поле «" + name + "» в бланке.")
      at(x1, if bottom { y - height / 1pt } else { y }, frame)
    }

    block(width: 100%, height: 100%, breakable: false, {
      at(85.1, 113.5, block(width: area.width, align(center, {
        if emblem != none {
          image(emblem, width: 70.2pt, height: 79.2pt, fit: "contain")
        } else {
          // Только демонстрационный PDF без распространения герба.
          box(width: 70.2pt, height: 79.2pt, align(center + horizon, text(size: 10pt)[Место для герба]))
        }
      })))
      field(197.13, university.ministry)
      field(219.69, university.type, x1: 125, x2: 527.2, lines: 2)
      field(245.37, strong[«#university.name»])
      field(260.99, strong(university.short), size: 16pt)
      field(290.68, emph(unit.institute), size: 10pt, name: "институт")
      field(303.28, emph(unit.department), size: 10pt, lines: 1, name: "кафедра")

      // Вторая строка темы занимает всю ширину бланка.
      let after(x1, label) = x1 + 482 * (measure(label).width + 2pt) / area.width
      let theme(x1, x2, y, underline-y, next-y) = {
        let prefix = [Тема #genitive]
        let offset = measure(prefix).width + 4pt
        field(y, prefix, side: left, x1: x1)
        field(y, par(first-line-indent: (amount: offset, all: true), topic),
          side: left, x1: x1, x2: x2, lines: 2, leading: (next-y - underline-y) * 1pt - 12pt,
          name: "тема")
        rule(x1 + 482 * offset / area.width, underline-y, x2)
        rule(x1, next-y, x2)
      }
      let blank(w) = box(width: w, baseline: 1.2pt, line(length: w, stroke: 0.5pt))
      render(field, rule, theme, blank, after, genitive)
    })
  })
}
