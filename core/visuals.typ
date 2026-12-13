// ГОСТ 7.32-2017, 6.5–6.6 и 6.17.1. Учебная копия, с. 15–17, 22.
// https://online-edu.mirea.ru/mod/resource/view.php?id=823509
#let _app = state("g732-appendix", none)

// 6.5.4–6.5.5, 6.6.4. Ссылка из другой части отчёта использует префикс
// и счётчик в месте назначения. Счётчики обнуляются при входе в приложение.
#let _number(n) = context {
  let prefix = _app.get()
  if prefix != none { prefix + "." }
  str(n)
}
#let _at(item) = context {
  let loc = item.location()
  let prefix = _app.at(loc)
  if prefix != none { prefix + "." }
  str(item.counter.at(loc).first())
}

// 6.5.7–6.5.8, 6.6.3. Одинарный интервал для многострочных подписей.
// В шаблоне шаг строки равен кеглю. Параметр leading задаёт
// промежуток между границами соседних строк.
#let _compact(body) = {
  set text(top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: false)
  set par(first-line-indent: 0pt, justify: false, leading: 0em, spacing: 0em)
  body
}

#let illustration(body, caption: none, note: none, alt: none) = {
  assert(caption != none and caption != [] and caption != "", message: "Добавьте название рисунка.")
  figure(
    kind: image, caption: caption, alt: alt, supplement: none, numbering: _number,
    {
      body
      if note != none { block(_compact(note)) }
    },
  )
}

// 6.5.1 допускает компьютерные распечатки. Представлять короткий
// фрагмент кода как рисунок — выбор профиля.
#import "listing.typ": code-block
#let code-figure(body, caption: none, ..options) = illustration(
  caption: caption, code-block(body, ..options),
)

#let listing(body, caption: none, ..options) = {
  assert(caption != none and caption != [] and caption != "", message: "Добавьте название листинга.")
  figure(kind: raw, caption: caption, supplement: none, numbering: _number,
    code-block(body, split: true, ..options))
}

// Входные данные остаются настоящей таблицей. Первая строка содержит
// заголовки граф. Размер шрифта в ячейках допускает уменьшение по 6.6.7.
#let data-table(columns: (), header: (), caption: none, ..cells) = {
  assert(caption != none and caption != [] and caption != "", message: "Добавьте название таблицы.")
  let columns = if type(columns) == int { (1fr,) * columns } else { columns }
  assert(columns.len() > 0 and header.len() == columns.len(),
    message: "Для каждой графы нужен заголовок.")
  assert(cells.named().len() == 0, message: "Неизвестный параметр таблицы.")
  assert(cells.pos().len() > 0, message: "Таблица не содержит данных.")
  figure(
    kind: table, caption: caption, supplement: none, numbering: _number,
    table(columns: columns, table.header(..header), ..cells),
  )
}

// 6.6.3. Номер и название входят в повторяемую головку. Реальная
// страница первой строки учитывает перенос таблицы целиком на новый лист.
#let _table(it, cfg) = context {
  let code = it.kind == raw
  let cols = if code { (1fr,) } else { it.body.columns }
  let rows = if code { () } else { it.body.children }
  let title = table.cell(
    colspan: cols.len(), align: left, stroke: none, inset: (x: 0pt, top: 0pt, bottom: 5pt),
    context {
      set text(size: cfg.size, hyphenate: false)
      set par(leading: 0pt, spacing: 0pt)
      let n = _at(it)
      if here().page() == it.location().page() {
        [#(if code { "Листинг" } else { "Таблица" })~#n — #it.caption.body]
      } else {
        [Продолжение #(if code { "листинга" } else { "таблицы" })~#n]
      }
    },
  )
  set text(size: cfg.small)
  set align(left)
  // Сохраняем компактные строки целиком. Для заведомо длинной строки
  // можно явно указать table.cell(breakable: true) в каждой её ячейке.
  set table.cell(breakable: false)
  set par(first-line-indent: 0pt, justify: false, leading: cfg.table-leading, spacing: cfg.table-leading)
  if code {
    table(columns: cols, stroke: none, inset: 0pt, table.header(title),
      table.cell(breakable: true, it.body))
  } else { table(
    columns: cols,
    stroke: cfg.stroke,
    inset: cfg.cell-inset,
    align: (x, y) => if y == 1 { center + horizon } else { left + horizon },
    table.header(title, ..rows.first().children),
    ..rows.slice(1),
  ) }
}

#let managed-figure(it) = it.numbering == _number

#let visuals(body, cfg: none) = {
  show figure.caption.where(kind: image, numbering: _number): it => {
    align(center, _compact([Рисунок~#it.counter.display(_number) — #it.body]))
  }
  show figure.where(kind: image, numbering: _number): it => layout(area => {
    let box = measure(it, width: area.width)
    assert(box.height <= page.height - cfg.margins.top - cfg.margins.bottom + 0.1pt,
      message: "Рисунок вместе с подписью выходит за пределы листа. Разделите его или вынесите код в приложение.")
    it
  })
  show figure.where(kind: table, numbering: _number): set block(breakable: true)
  show figure.where(kind: raw, numbering: _number): set block(breakable: true)
  show figure.where(kind: table, numbering: _number): it => _table(it, cfg)
  show figure.where(kind: raw, numbering: _number): it => _table(it, cfg)
  show ref.where(form: "normal"): it => context {
    let dst = it.element
    if dst != none and dst.func() == figure and dst.numbering == _number {
      link(dst.location(), _at(dst))
    } else { it }
  }
  body
}
