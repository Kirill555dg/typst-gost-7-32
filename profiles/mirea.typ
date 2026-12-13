// Это дополнительный учебный профиль, а не утверждённый вузом бланк.
// Положение РТУ МИРЭА о ВКР бакалавра, 1.2.1, пп. 5.1, 5.3, разд. 6.
// https://www.mirea.ru/docs/177322/
// Приоритет у действующего листа задания и методических указаний кафедры.
#import "../src/style.typ": report
#import "../src/structure.typ": section, contents

#let university = (
  ministry: "МИНОБРНАУКИ РОССИИ",
  type: "Федеральное государственное бюджетное образовательное учреждение высшего образования",
  name: "МИРЭА – Российский технологический университет",
  short: "РТУ МИРЭА",
  city: "Москва",
)

// Пример подразделения. Профиль подготовки и кафедра — разные поля.
// https://www.mirea.ru/education/the-institutes-and-faculties/institut-informatsionnykh-tekhnologiy/the-structure-of-the-institute/department-of-instrumental-and-applied-software/
#let iit = (
  institute: "Институт информационных технологий",
  department: "Кафедра инструментального и прикладного программного обеспечения",
  program: "09.03.04 Программная инженерия",
)

// Внешний бланк допускает готовые страницы, например form-page(read("title.pdf", encoding: none)).
// При изменении полей только для бланка применяется локальный set page.
// Базовый профиль продолжает счёт страниц. Брендбук не меняет текст записки.
#let study(body, title: none, assignment: none, font: "Times New Roman") = {
  assert(title != none, message: "Передайте титульный лист по бланку своей кафедры.")
  show: report.with(font: font)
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
