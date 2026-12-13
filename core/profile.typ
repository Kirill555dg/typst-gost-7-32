// Основа ГОСТ 7.32-2017, 6.1–6.3, 6.5–6.8. Конкретный шрифт, шаг
// в пунктах, интервалы у заголовков и вид кода — выбор этого профиля.
// https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=10
#let base = (
  font: "Times New Roman", size: 14pt, small: 12pt,
  margins: (left: 30mm, right: 15mm, top: 20mm, bottom: 20mm),
  indent: 12.5mm, leading: 0.5em, justify: true,
  heading-leading: 0.5em, heading-gap: 1em, bold-depth: 2,
  table-leading: 0.5em, stroke: 0.5pt, cell-inset: (x: 4pt, y: 3pt),
  code-font: "DejaVu Sans Mono", code-size: 12pt, highlight: false,
  code-frame: true, code-padding: 6pt, document: "настоящем отчёте о НИР",
)

// Наследуются только переданные уровни, справа налево растёт общность.
// Неизвестный параметр останавливает сборку, опечатка не меняет стиль молча.
#let profile(..args) = {
  let p = base
  for layer in args.pos() + (args.named(),) {
    for (key, value) in layer {
      assert(key in base, message: "Неизвестный параметр профиля " + key)
      if type(base.at(key)) == dictionary {
        for k in value.keys() {
          assert(k in base.at(key), message: "Неизвестное поле " + key + "." + k)
        }
        p.at(key) += value
      } else {
        assert(type(value) == type(base.at(key)), message: "Неверный тип параметра " + key)
        p.at(key) = value
      }
    }
  }
  assert(p.size >= 12pt and p.small >= 12pt and p.code-size >= 12pt,
    message: "Размеры в печатном профиле должны быть от 12 пт.")
  assert(p.bold-depth in range(0, 6), message: "Глубина выделения должна быть от 0 до 5.")
  p
}
#let active = state("gost-7-32-profile", base)
