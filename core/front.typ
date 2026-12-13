// ГОСТ 7.32-2017, 5.3, 5.5–5.6 и 6.12–6.15.
// https://online-edu.mirea.ru/mod/resource/view.php?id=823509
#import "structure.typ": section, app-count
#import "profile.typ": active
#import "sources.typ": source-count

// 6.12.1. Считаем объекты по всему отчёту, включая приложения,
// поскольку там локальная нумерация начинается заново.
#let abstract(body, keywords: (), books: 1, totals: (:)) = {
  assert(keywords.len() >= 5 and keywords.len() <= 15, message: "Реферату нужны 5–15 ключевых слов или словосочетаний.")
  assert(keywords.all(k => type(k) == str and k.trim() != "" and not k.ends-with(".")),
    message: "Проверьте ключевые слова и уберите конечную точку.")
  assert(type(books) == int and books >= 1)
  section(outlined: false)[Реферат]
  context {
    let pages = totals.at("pages", default: counter(page).final().first())
    let figs = totals.at("figures", default: query(figure.where(kind: image)).len())
    let tables = totals.at("tables", default: query(figure.where(kind: table)).len())
    let refs = totals.at("sources", default: source-count())
    let apps = totals.at("appendices", default: app-count.final().first())
    [Отчёт #pages~с., #books~кн., #figs~рис., #tables~табл., #refs~источн., #apps~прил.]
  }
  par(first-line-indent: 0pt, justify: false, text(hyphenate: false, upper(keywords.join(", "))))
  [#metadata(none)<g732-abstract-start>]
  body
  [#metadata(none)<g732-abstract-end>]
}

// 6.14, 6.15. Оба перечня остаются списками. Сетка выравнивает тире,
// висячий отступ — продолжения определений. Число таблиц не меняется.
// https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=17
#let _pairs(pairs, width, symbols: false) = {
  assert(pairs.len() > 0, message: "Не создавайте пустой перечень.")
  assert(pairs.all(p => type(p) == array and p.len() == 2 and p.all(v => v not in (none, [], ""))),
    message: "Передайте пары из названия и пояснения.")
  if symbols {
    [#metadata(pairs.len())<g732-symbol-count>]
  }
  block(sticky: true, breakable: false, width: 100%)[
    #set text(hyphenate: false)
    #set par(justify: false)
    #context [#h(active.get().indent)В #active.get().document применяют следующие]
    #if symbols { [сокращения~и~обозначения:] } else { [термины~с~соответствующими определениями:] }
  ]
  set par(first-line-indent: 0pt, justify: false)
  layout(area => {
    // Треть строки — предел автоматической ширины, а не требование ГОСТ.
    let col = if width == auto {
      calc.min(area.width / 3, calc.max(..pairs.map(p => measure(p.first()).width)))
    } else if type(width) == ratio {
      area.width * width
    } else { width }
    let indent = measure([—]).width + 0.4em
    assert(type(col) == length and col.to-absolute() > 0pt
      and (col + indent + 0.6em).to-absolute() < area.width,
      message: "Ширина первой колонки должна оставлять место для пояснения.")
    grid(
      columns: (col, 1fr), column-gutter: 0.6em, row-gutter: par.leading,
      align: left + top,
      ..pairs.map(((key, value)) => {
        let detail = par(hanging-indent: indent)[—#h(0.4em)#value]
        // Короткое определение переносим целиком. Для длинного даём
        // тексту перейти на другую страницу без выхода за нижнее поле.
        let split = measure(detail, width: area.width - col - 0.6em).height > area.height / 2
        (grid.cell(breakable: split, key), grid.cell(breakable: split, detail))
      }).flatten(),
    )
  })
}

#let glossary(width: auto, ..pairs) = {
  section[Термины и определения]
  _pairs(pairs.pos(), width)
}

#let abbreviations(width: auto, ..pairs) = {
  section[Перечень сокращений и обозначений]
  _pairs(pairs.pos(), width, symbols: true)
}

// 5.6.2 допускает общее название. Сохраняем обе вводные фразы из 5.5.2
// и 5.6.1 и алфавитный порядок внутри каждой переданной группы.
// https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=9
#let definitions(terms: (), symbols: (), width: auto) = {
  section[Определения, обозначения и сокращения]
  _pairs(terms, width)
  v(0.5em)
  _pairs(symbols, width, symbols: true)
}
