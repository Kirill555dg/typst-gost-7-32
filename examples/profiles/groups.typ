#import "../../core/lib.typ": *
#import "../atlas/sources.typ": records
#show: report.with(title-page: false)

// Ключи в словаре и группах не определяют номера отсылок.
#let groups = (
  "Протоколы и адресация": ("uri", "http"),
  "Форматы данных": ("csv", "json"),
)

= Передача и хранение данных
Сервис передаёт объект JSON в кодировке UTF-8~#cite-source("json", page: 9).
Клиент выполняет запрос методом GET по протоколу HTTP~#cite-source("http").
Для сводного отчёта записи выгружают в файл CSV~#cite-source("csv").

Ресурс задают с помощью URI~#cite-source("uri", page: "4–5"). Содержимое ответа проверяют по правилам HTTP и JSON~#cite-source("http", "json").

#section[Список использованных источников]
// Демонстрация механизма на четырёх источниках. Фактический минимум
// берут из задания или действующей методички.
#source-list(records, groups: groups, minimum: 4)
#check-report(research: false)
