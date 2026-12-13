// ГОСТ 7.32-2017, пп. 5.10, 6.9 и 6.16.
// https://online-edu.mirea.ru/mod/resource/view.php?id=823509
// Первые отсылки задают порядок внутри списка или явно заданной группы.
// Метки отсылок не зависят от полученного номера. Поэтому запрос стабилен.
#import "profile.typ": active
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
    let lists = query(<g732-list>)
    assert(lists.len() == 1, message: "Нужен один список источников source-list().")
    let orders = query(<g732-order>)
    // При ошибке классификации диагностику формирует только source-list.
    if orders.len() == 0 { return [] }
    let order = orders.first().value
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

// В НИР группировка должна сохранять общий порядок по 6.16 (см. check.typ).
// https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=17
// В отдельном учебном профиле названия и порядок
// разделов определяет автор. Число и очерёдность записей зависят
// от фактических отсылок, включая отсылки из приложений.
#let _sections(records, groups, keys) = {
  if groups == none { return ((none, keys),) }
  assert(type(groups) == dictionary, message: "Разделы источников задают словарём.")
  let assigned = (:)
  for (title, members) in groups {
    assert(title.trim() != "" and type(members) == array, message: "Нужны название раздела и массив ключей.")
    for key in members {
      assert(type(key) == str and key in records, message: "Неизвестный ключ раздела " + repr(key))
      assert(key not in assigned, message: "Повторная классификация источника " + key)
      assigned.insert(key, title)
    }
  }
  for key in keys {
    assert(key in records, message: "Не найден источник " + key)
    assert(key in assigned, message: "Не указан раздел источника " + key)
  }
  groups.keys().map(title => (title, keys.filter(k => assigned.at(k) == title)))
}

// По п. 6.16 число с точкой начинает абзац. В справочном приложении Д
// есть примеры без точки, но требование основного текста имеет приоритет.
#let source-list(records, indent: auto, groups: none, minimum: 0) = {
  [#metadata(none)<g732-list>]
  assert(type(records) == dictionary, message: "Нужен словарь библиографических записей.")
  assert(type(minimum) == int and minimum >= 0, message: "Минимум источников должен быть целым неотрицательным числом.")
  context {
    let keys = _keys()
    assert(keys.len() > 0, message: "Нет отсылок к источникам.")
    assert(keys.len() >= minimum, message: "Требуется не менее " + str(minimum)
      + " источников, процитировано " + str(keys.len()) + ".")
    let sections = _sections(records, groups, keys)
    // Один список задаёт номера и для отсылок, и для самих записей.
    let order = sections.map(pair => pair.last()).flatten()
    [#metadata(order)<g732-order>]
    let n = 0
    show link: set text(fill: black)
    for (title, members) in sections {
      if members.len() == 0 { continue }
      if title != none {
        block(sticky: true, breakable: false, par(first-line-indent: 0pt, justify: false, title))
      }
      for key in members {
        n += 1
        // Ошибка одной записи не должна удалять остальные цели переходов.
        let entry = context {
          assert(key in records, message: "Не найден источник " + key)
          let item = records.at(key)
          assert((type(item) == content and item != []) or (type(item) == str and item.trim() != ""),
            message: "Пустая или неверная запись источника " + key)
          item
        }
        let offset = if indent == auto { active.get().indent } else { indent }
        par(first-line-indent: (amount: offset, all: true))[#text(str(n) + ".")#_anchor(key)~#entry]
      }
    }
  }
}
