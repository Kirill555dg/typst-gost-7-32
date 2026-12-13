#import "../../lib.typ": *
#show: report.with(title-page: false)
#let guide = "https://typst.app/docs/reference/model/link/"
#let records = (
  manual: [Link #"//" Typst Documentation. — URL: #link(guide) (дата обращения: 13.12.2026).],
)

= Проверка переходов в документе

В PDF ссылка может вести к записи внутри документа или на внешний сайт~#cite-source("manual").
Номер в квадратных скобках открывает описание источника.

Для воспроизведения примера откройте #link("https://typst.app/")[сайт Typst].
Адрес для ввода вручную — #link("https://typst.app/").

#section[Список использованных источников]
#source-list(records)
#check-report(research: false)
