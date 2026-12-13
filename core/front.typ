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

#let _pairs(pairs) = {
  set par(first-line-indent: 0pt, justify: false)
  for (term, definition) in pairs {
    par[#term~— #definition]
  }
}

#let glossary(..pairs) = {
  section[Термины и определения]
  context [В #active.get().document применяют следующие термины с соответствующими определениями:]
  parbreak()
  _pairs(pairs.pos())
}

#let abbreviations(..pairs) = {
  section[Перечень сокращений и обозначений]
  context [В #active.get().document применяют следующие сокращения и обозначения:]
  parbreak()
  _pairs(pairs.pos())
}
