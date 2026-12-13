// РТУ МИРЭА, приказ от 05.10.2026 № 2691, п. 2.5.2 и приложение 2, с. 12.
// https://www.mirea.ru/upload/iblock/4b9/dxb09curz4it1i65s11il8c9p45ei0b3/Poryadok_organizacii_KP_pub.pdf#page=12
// Электронная подпись на с. 13 удостоверяет Порядок. В задание она не входит.
#let assignment-2026(topic, kind: "work", subject: none, author: none,
  group: none, reviewer: none, materials: none, questions: (), deadline: none,
  continuation: none, unit: auto, emblem: none, sample: false) = {
  import "forms-2026.typ": form
  let project = kind == "project"
  assert(materials != none and materials != [] and materials != "",
    message: "Укажите исходные данные для работы.")
  assert(type(questions) == array and questions.len() in (1, 2, 3),
    message: "Заполните до трёх строк перечня. Продолжение передайте в continuation.")
  let accusative = if project { "курсовой проект" } else { "курсовую работу" }
  form(topic, kind, subject, author, group, reviewer, unit, emblem, sample,
    (field, rule, theme, blank, after, genitive) => {
      field(322.92, strong[ЗАДАНИЕ])
      field(336.60, strong[на выполнение #genitive])
      field(350.28, [по дисциплине])
      field(379.4, subject, name: "дисциплина")
      rule(92.18, 392.75, 551.25)
      theme(92.18, 551.25, 400.5, 413.63, 435.47)

      field(450.12, [Студент], x1: 92.18, side: left)
      field(448, author, x1: 136, x2: 438, name: "студент")
      rule(136, 461.15, 438)
      field(450.12, [Группа], x1: 440.47, side: left)
      field(448, group, x1: 480, x2: 551.25, name: "группа")
      rule(480, 461.15, 551.25)

      let small = field.with(size: 10pt, side: left, x1: 92.18, x2: 551.25)
      small(471.9, strong[Исходные данные:])
      rule(180, 481.03, 551.25)
      small(469.9, materials, x1: 182, name: "исходные данные")
      let label = strong[Перечень вопросов, подлежащих разработке, и обязательного материала:]
      small(492.42, label)
      rule(after(92.18, text(size: 10pt, label)), 501.55, 551.25)
      for (i, y) in (520.13, 537.03, 554.08).enumerate() {
        small(y - 11, questions.at(i, default: []), name: "вопрос " + str(i + 1))
        rule(92.85, y, 551.25)
      }
      let date = [«#blank(17.8pt)»#blank(42.7pt)20#blank(12.5pt) г.]
      rule(92.18, 569.35, 551.25)
      small(579.42, strong[Срок представления к защите #genitive])
      small(579.42, [до #if deadline == none { date } else { deadline }],
        x1: 405.79, side: right, name: "срок представления к защите")
      rule(92.18, 590.11, 551.25)

      let sign(y, action, who, name, date-y) = {
        small(y, strong[Задание на #accusative])
        small(y + 10, strong(action))
        rule(139, y + 19.1, 246)
        rule(291, y + 19.1, 386)
        small(y + 20, emph[(подпись #who)], x1: 267, x2: 410, side: center)
        small(y + 18.5, name, x1: 424, side: center, bottom: true, lines: 2, name: "Ф.И.О. " + who)
        small(y + 20, emph[(Ф.И.О. #who)], x1: 424, side: center)
        small(date-y, date, x1: 425, side: right)
      }
      sign(613.38, [выдал], "руководителя", reviewer, 653.61)
      sign(689.49, [получил], "обучающегося", author, 728.85)
    })
  // П. 2.5.2. При большом объёме продолжение печатают на обороте листа.
  // Счётчик страниц и колонтитулы задаёт основной профиль документа.
  if continuation != none {
    pagebreak(weak: true)
    align(center, strong[Продолжение задания на #accusative])
    continuation
  }
}
