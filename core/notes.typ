// ГОСТ 7.32-2017, 6.7–6.8. https://online-edu.mirea.ru/mod/resource/view.php?id=823509
#import "structure.typ": app
#let notes(..items) = {
  let items = items.pos()
  assert(items.len() > 0)
  if items.len() == 1 {
    par[Примечание — #items.first()]
  } else {
    par[Примечания]
    for (i, body) in items.enumerate() { par[#(i + 1)~#body] }
  }
}

#let explain(..symbols) = {
  for (i, pair) in symbols.pos().enumerate() {
    let (symbol, meaning) = pair
    par[#if i == 0 [где~]#symbol~— #meaning]
  }
}

// 6.8.3–5. Для ссылки нужен префикс места формулы, а не места ссылки.
#let eq-number(n) = context {
  let letter = app.get()
  if letter != none { [(#letter.#n)] } else { [(#n)] }
}
#let eq-ref(loc) = {
  let letter = app.at(loc)
  let n = counter(math.equation).at(loc).first()
  if letter != none { [(#letter.#n)] } else { [(#n)] }
}
