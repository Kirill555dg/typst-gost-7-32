// Общая ширина полосы соответствует 100 %. Значения видны и без заливки.
#let weight-chart() = {
  let track(a, b) = grid(
    columns: (a * 1fr, b * 1fr),
    stroke: 0.6pt, inset: 5pt, align: center,
    fill: (x, y) => if x == 0 { luma(214) } else { white },
    [#a~%], [#b~%],
  )
  grid(columns: (auto, 95mm), column-gutter: 10pt, row-gutter: 8pt, align: left + horizon,
    [Вес по сериям], track(50, 50),
    [Вес по запросам], track(80, 20),
  )
}

#let errors-chart(rows) = {
  let blocks = range(4).map(i => {
    let count = rows.slice(10 * i, 10 * i + 10).map(pair => pair.sum()).sum()
    let start = 10 * i + 1
    let finish = 10 * i + 10
    ([#start–#finish], grid(columns: (auto,) * count, column-gutter: 1.2mm,
      ..range(count).map(_ => square(size: 4.5mm, fill: black)),
    ), [#count])
  })
  grid(columns: (auto, 70mm, auto), align: left + horizon, gutter: 9pt,
    [Номера пар], [Распределение ошибок], [Число ошибок], ..blocks.flatten())
}
