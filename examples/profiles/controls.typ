#import "../../core/lib.typ": *
// Вымышленные условия для демонстрации наследования. Ни один слой не обязателен.
#let institute = (margins: (left: 31mm),)
#let department = (cell-inset: (x: 8pt), stroke: 0.8pt)
#let unit = profile(base, institute, department, heading-leading: 0em)
#let local = profile(unit, margins: (left: 30mm), font: "Libertinus Serif", size: 13pt,
  bold-depth: 3, heading-gap: 0.6em, justify: false, code-font: "Courier New", code-padding: 9pt)
#assert.eq(local.margins, base.margins)
#assert.eq(local.cell-inset.y, base.cell-inset.y)
#show: report.with(style: local, title-page: false)
#contents(title: [Путеводитель])
#section[Параметры документа]
Настройки этого примера вымышлены. Пользовательская гарнитура, основной кегль 13~пт и выравнивание влево действуют только в данном документе.

= Сравнение двух вариантов конфигурации для раздела с длинным наименованием
== Параметры
=== Состав
Горизонтальный отступ ячеек в таблице~@cells равен 8~пт. Вертикальный отступ унаследован.

#data-table(columns: 2, caption: [Два параметра границ], header: ([Параметр], [Значение]),
  [Толщина линии], [0,8 пт], [Отступ ячейки слева], [8 пт]) <cells>

=== Перенос
Проверка кода представлена в листинге~@lang.
#listing(caption: [Проверка объёма], lang: "python", highlight: true)[
```
if total <= 0:
    raise ValueError("Ожидается положительное число")
```
] <lang>
#check-report(research: false)
