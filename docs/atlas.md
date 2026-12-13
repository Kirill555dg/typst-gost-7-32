# Атлас отчёта о НИР

[Открыть PDF](_files/atlas.pdf) · [Собираемый документ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/report.typ) показывает промежуточный отчёт с двумя листами титула. Направление исследования и тема этапа различаются. Организации, подписи и результаты условны. В основе примера один [журнал из 40 пар пакетов](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/data.typ). По нему вычисляются итоги двух серий, строятся таблицы и диаграммы.

Из корня пакета выполните `typst compile --root . examples/atlas/report.typ atlas.pdf`. Номера ниже относятся к контрольной сборке A4 с Times New Roman 14 пт. В другом профиле ищите раздел по названию или по метке. Статус нормы и допустимые варианты приведены в [карте ГОСТ](rules.md).

## От начала до конца

| Лист | Что посмотреть | Где менять |
|---|---|---|
| 1 | Реквизиты, грифы, разные названия исследования и отчёта, этап, подписи, отметка о продолжении | [title.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/title.typ) — `research-title`, `study`, `title`, `stage`, `leaders` |
| 2 | Перенос подписей на отдельный лист. Город и год остались на первом. Оба листа участвуют в счёте без печатного номера | [title.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/title.typ) — `continuation` |
| 3 | Первый видимый номер страницы. Должности, место подписи, ссылки на подготовленные разделы, организация соисполнителя | [title.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/title.typ) — `team`, `contributors`, `parts`, `organization` |
| 4 | Автоматический объём, число книг, рисунков, таблиц, источников, приложений. Ключевые слова и текст с разными отступами | [abstract.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/abstract.typ) — `abstract`, `keywords` |
| 5 | Три уровня содержания, отточия и страницы. Сравните перенос длинного названия раздела и приложения. Входные листы исключены | [report.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/report.typ) — `contents`. Заголовки берутся из разделов |
| 6–7 | Термины с определениями, отдельный перечень сокращений. Порядок задаётся при передаче пар | [terms.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/terms.typ) — `glossary`, `abbreviations` |
| 8 | Структурный заголовок без номера. Цифровое перечисление со скобками, отсылки к приложениям в порядке появления | [introduction.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/introduction.typ) — `section`, `+`, `@log`, `@control` |
| 9 | Двухстрочное название раздела, подразделы и озаглавленные пункты. Подпункты 1.2.2.1 и 1.2.2.2 без заголовков. Буквенное перечисление и одиночное примечание | [protocol.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/protocol.typ) — `=`, `==`, `===`, `points`, `alphabetic`, `notes` |
| 9 | Отсылка на страницу, диапазон страниц, группу источников. Повторный ключ сохраняет номер | [protocol.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/protocol.typ) — `cite-source`, `page`, пара ключа и страниц |
| 10 | Основной текст обрамляет формулу. Номер у правого поля, отсылка в скобках и расшифровка символов. В подразделе 2.2 единственный пункт без номера | [aggregate.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/aggregate.typ) — `@single`, `@equal`, `@weighted`, `explain`, `points` |
| 11 | Многострочные названия таблицы и рисунка. Разные выравнивания, одинарный интервал подписей, перенос текста в головке. Примечания с номерами, пояснение перед подписью рисунка, сноска внизу, список с тире | [results.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/results.typ) — `data-table`, `notes`, `illustration`, `note`, `alt`, `footnote`, `-`. [Графика](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/plots.typ) — `weight-chart` |
| 12 | Вывод, численная оценка, практическая рекомендация и границы результата | [conclusion.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/conclusion.typ) — `section` |
| 13 | Первое упоминание задаёт порядок записей независимо от порядка ключей. Четвёртый источник впервые упомянут в приложении А. Адреса и номера активны | [sources.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/sources.typ) — `source-list`, `link` |
| 14–15 | Статус приложения в содержании, длинный заголовок, подразделы А.1 и А.2. Отдельная нумерация объектов, 40 строк, повтор головки и обозначение продолжения без повторного названия | [appendices.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/appendices.typ) — `appendix`, `status`, `@journal`. [Графика](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/plots.typ) — `errors-chart` |
| 16 | Формула Б.1, ссылки в обе стороны между приложениями и основным текстом. Короткая распечатка на Python как рисунок Б.1 | [appendices.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/appendices.typ) — `@difference`, `@recount`, `code-figure` |
| Вся сборка | Проверка состава НИР, первой ссылки, положения таблиц, рисунков и порядка приложений | [report.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/report.typ) — `check-report()`. [Границы проверки](checks.md) |

## Один текст в разных профилях

[body.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/body.typ) объединяет общие части от терминов до последнего приложения. В другом профиле подключите собственные титул, аннотацию и содержание, затем один раз включите этот файл. Для названия и краткого описания импортируйте строки `topic` и `summary` из [data.typ](https://github.com/Kirill555dg/typst-gost-7-32/blob/main/examples/atlas/data.typ). Настройка страницы и вызов проверки остаются во входном файле каждого профиля.

При изменении чисел сверяйте и контрольный расчёт. В примере первая серия содержит 784 успеха из 800, вторая — 176 из 200. Объединение даёт 960 из 1000, или 96 %. Среднее двух процентов равно 93 %. Утверждение `assert.eq` напомнит изменить интерпретацию при других данных. Отдельный расчёт на Python в приложении Б служит независимой проверкой этих величин.
