#import "../lib.typ": *
#show: report.with(title-page: false)
#let refs = (
  unused: [Неиспользованная запись.],
  templ: [Вторая запись. Проверка переноса длинного описания на следующую строку.],
  report: [Первая запись. Проверка перехода к #link("https://typst.app/")[странице проекта].],
  extra: [Третья запись из приложения.],
)
#context assert.eq(source-count(), 3)
Первая отсылка~#cite-source("report"). Повтор со страницей~#cite-source("report", page: 17).
Две работы~#cite-source("templ", "report").
Уточнение страниц~#cite-source(("templ", "7–9"), ("report", 22)).
#pagebreak()
#align(center)[СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ]
#source-list(refs)
#pagebreak()
Ссылка из приложения~#cite-source("extra").
