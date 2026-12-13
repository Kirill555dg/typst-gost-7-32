// РТУ МИРЭА, приказ от 05.10.2026 № 2691, п. 2.5.1 и приложение 1, с. 11.
// https://www.mirea.ru/upload/iblock/4b9/dxb09curz4it1i65s11il8c9p45ei0b3/Poryadok_organizacii_KP_pub.pdf#page=11
// Служебные колонтитулы Порядка в работу не входят. Бланк не содержит
// города и года. Даты и подписи заполняются при сдаче и допуске к защите.
#let course-2026(topic, kind: "work", subject: none, author: none,
  group: none, reviewer: none, unit: auto, emblem: none, sample: false) = {
  import "forms-2026.typ": form
  let project = kind == "project"
  let title = if project { "Курсовой проект" } else { "Курсовая работа" }
  form(topic, kind, subject, author, group, reviewer, unit, emblem, sample,
    (field, rule, theme, blank, after, genitive) => {
      field(340.92, strong(upper(title)))
      field(354.72, [по дисциплине])
      field(376.6, subject, name: "дисциплина")
      rule(85.1, 390.89, 567.1)
      theme(85.1, 567.1, 396.8, 409.97, 428.81)

      field(471.62, [Студент группы], x1: 89.66, side: left)
      field(511.82, [Руководитель], x1: 89.66, side: left)
      field(525.62, genitive, x1: 89.66, side: left)
      let signature(y, value, caption-y, caption, who) = {
        field(y - 1, value, x1: 210.41, x2: 444.43,
          lines: 3, leading: 1.8pt, bottom: true, name: "данные " + who)
        rule(210.41, y, 444.43)
        rule(473.86, y, 551.86)
        field(caption-y, caption, x1: 210.41, x2: 444.43, size: 10pt)
        field(caption-y, [(подпись #who)], x1: 458.62, x2: 567.1, size: 10pt)
      }
      signature(482.65, [#author, #group], 488.34, [(Ф.И.О., учебная группа)], "студента")
      signature(550.45, reviewer, 552.9, [(Ф.И.О., должность, звание, ученая степень)], "руководителя")

      field(597.62, title, side: left)
      field(613.46, if project { [представлен к защите] } else { [представлена к защите] }, side: left)
      field(654.89, if project { [Допущен к защите] } else { [Допущена к защите] }, side: left)
      for y in (613.46, 654.89) {
        field(y, [«#blank(21pt)»#blank(54pt)20#blank(15pt) г.], x1: 332.95, side: left)
      }
    })
}
