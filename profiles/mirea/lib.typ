// Это дополнительный учебный профиль, а не утверждённый вузом бланк.
// Положение РТУ МИРЭА о ВКР бакалавра, 1.2.1, пп. 5.1, 5.3, разд. 6.
// https://www.mirea.ru/docs/177322/
// Приоритет у действующего листа задания и методических указаний кафедры.
#import "../../core/lib.typ": report, section, contents, profile
#let base = profile(document: "настоящей работе")

#import "university.typ": university
#import "course-2026.typ": course-2026
#import "iit.typ": iit

// Внешний бланк допускает готовые страницы, например form-page(read("title.pdf", encoding: none)).
// При изменении полей только для бланка применяется локальный set page.
// Базовый профиль продолжает счёт страниц. Брендбук не меняет текст записки.
#let study(body, title: none, assignment: none, style: (:), font: auto) = {
  assert(title != none, message: "Передайте титульный лист по бланку своей кафедры.")
  show: report.with(style: profile(base, style), font: font)
  title
  if assignment != none {
    pagebreak(weak: true)
    assignment
  }
  pagebreak(weak: true)
  body
}

#let form-page(file, page-number: 1) = {
  set page(paper: "a4", margin: 0pt, footer: none)
  image(file, format: "pdf", page: page-number, width: 100%, height: 100%, fit: "contain")
}

// Макет для черновика курсовой. Год, ФИО и должность не наследуются.
// Для ВКР нужен отдельный бланк из приложения 5 к Положению.
#let coursework-title(topic, subject: none, author: none, group: none,
  reviewer: none, year: none, unit: iit, org: university, emblem: none) = {
  for item in (topic, subject, author, group, reviewer, year) {
    assert(item != none and item != "" and item != [], message: "Заполните реквизиты курсовой.")
  }
  set par(first-line-indent: 0pt, justify: false, leading: 0.2em)
  set text(hyphenate: false)
  set align(center)
  if emblem != none { emblem }
  [#org.ministry \ #org.type \ «#org.name» \ #strong(org.short)]
  v(1em)
  [#unit.institute \ #unit.department]
  v(1fr)
  [*КУРСОВАЯ РАБОТА* \ по дисциплине «#subject» \ на тему \ #strong(topic)]
  v(1fr)
  grid(columns: (1fr, auto), column-gutter: 5mm, row-gutter: 1.5em, align: (left, right),
    [Студент группы #group], author, [Руководитель], reviewer,
  )
  v(1fr)
  [#org.city #year]
}

// Положение о ВКР, п. 5.1, с. 13. Аннотация отличается от реферата НИР.
// Для проверки лимита текст принимается строкой, слова считаются по пробелам.
#let annotation(summary) = {
  assert(type(summary) == str and summary.trim() != "", message: "Нужен текст аннотации.")
  assert(summary.trim().split(regex("\\s+")).len() <= 150, message: "Аннотация длиннее 150 слов.")
  section(outlined: false)[Аннотация]
  text(summary)
}
#let bachelor-contents() = contents(title: [Оглавление])

#import "assignment-2026.typ": assignment-2026
