// ГОСТ 7.32-2017, пп. 5.10, 6.9 и 6.16.
// https://online-edu.mirea.ru/mod/resource/view.php?id=823509
// Порядок задают первые отсылки во всём отчёте, включая приложения.
// Метки отсылок не зависят от полученного номера. Поэтому запрос стабилен.
#let _keys() = query(<g732-citation>).map(item => item.value).flatten().dedup()
#let _anchor(key) = label("g732-source-" + key)

// Вызов в context возвращает число для первой строки реферата (п. 6.12.1).
#let source-count() = _keys().len()

#let cite-source(..items, page: none) = {
  let args = items.pos()
  assert(args.len() > 0 and items.named().len() == 0, message: "Передайте ключ источника.")
  assert(page == none or (args.len() == 1 and type(args.first()) == str),
    message: "Для нескольких отсылок передайте пары (ключ, страницы).")
  let entries = args.map(item => {
    let pair = if type(item) == str { (item, page) } else { item }
    assert(type(pair) == array and pair.len() == 2, message: "Нужен ключ или пара (ключ, страницы).")
    let (key, pages) = pair
    assert(type(key) == str and key.trim() != "", message: "Пустой или неверный ключ источника.")
    assert(pages == none or (type(pages) == int and pages > 0)
      or (type(pages) == str and pages.trim() != ""), message: "Уточните страницы источника " + key)
    pair
  })
  entries = entries.dedup()
  let keys = entries.map(pair => pair.first())
  [#metadata(keys)<g732-citation>]
  context {
    assert(query(<g732-list>).len() == 1, message: "Нужен один список источников source-list().")
    let order = _keys()
    // Номера в скобках — п. 6.9.1. Страницы и разделитель группы — дополнение
    // по ГОСТ Р 7.0.5-2008, пп. 7.4.2, 7.5.4. https://base.garant.ru/12167318/
    set text(fill: black)
    show link: set text(fill: black)
    let parts = entries.enumerate().map(((i, pair)) => {
      let (key, pages) = pair
      let n = order.position(k => k == key) + 1
      link(_anchor(key), {
        if i == 0 { "[" }
        if pages == none { [#n] } else { [#n,~с.~#pages] }
        if i == entries.len() - 1 { "]" }
      })
    })
    parts.join([; ])
  }
}

// По п. 6.16 число с точкой начинает абзац. В справочном приложении Д
// есть примеры без точки, но требование основного текста имеет приоритет.
#let source-list(records, indent: 1.25cm) = {
  assert(type(records) == dictionary, message: "Нужен словарь библиографических записей.")
  [#metadata(none)<g732-list>]
  context {
    let order = _keys()
    assert(order.len() > 0, message: "Нет отсылок к источникам.")
    show link: set text(fill: black)
    for (i, key) in order.enumerate() {
      // Ошибка одной записи не должна удалять остальные цели переходов.
      let entry = context {
        assert(key in records, message: "Не найден источник " + key)
        let item = records.at(key)
        assert((type(item) == content and item != []) or (type(item) == str and item.trim() != ""),
          message: "Пустая или неверная запись источника " + key)
        item
      }
      par(first-line-indent: (amount: indent, all: true))[#text(str(i + 1) + ".")#_anchor(key)~#entry]
    }
  }
}
