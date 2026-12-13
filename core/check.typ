// Проверки того, что выражается структурой Typst. Полный текст требований:
// https://online-edu.mirea.ru/mod/resource/view.php?id=823509
#import "structure.typ": is-app
#import "profile.typ": active
#import "visuals.typ": managed-figure

#let check-report(research: true) = context {
  let titles = query(heading)
  let apps = titles.filter(is-app)
  let in-app = false
  let seen = ()
  let last-level = 0
  let prev-page = 0
  for it in titles {
    let loc = it.location()
    let page = loc.page()
    if it.body.func() == text {
      let name = it.body.text.trim()
      assert(not name.ends-with("."), message: "Точка в конце заголовка на с. " + str(page))
      if it.numbering == none and not is-app(it) { seen.push(upper(name)) }
    }
    // 6.2.1, 6.4.1. Учитываем реальный номер страницы, в том числе после длинного раздела.
    if is-app(it) { in-app = true }
    if in-app and it.level == 1 {
      assert(is-app(it), message: "После приложения допустимы только вложенные разделы == и новые приложения.")
    }
    if it.level == 1 {
      assert(page > prev-page, message: "Два раздела на одной странице " + str(page))
    }
    if it.numbering != none {
      assert(it.level <= last-level + 1 and it.level <= 4,
        message: "Нарушена иерархия разделов на с. " + str(page))
    }
    last-level = if it.numbering == none and not is-app(it) { 0 } else { it.level }
    prev-page = page
  }
  // 6.5.1, 6.6.1, 6.17.2. Проверяем первое упоминание через @метку.
  let refs = query(ref)
  let previous = -1
  for item in query(figure).filter(x => x.kind in (image, table, raw)) + apps {
    let loc = item.location()
    if item.func() == figure {
      assert(managed-figure(item), message: "Для подписи используйте illustration, code-figure data-table или listing.")
    }
    let tag = item.at("label", default: none)
    assert(tag != none, message: "Нет метки у объекта на с. " + str(loc.page()))
    let pos = refs.position(r => r.target == tag)
    assert(pos != none, message: "Нет ссылки на " + repr(tag))
    assert(query(selector(ref).before(loc)).any(r => r.target == tag),
      message: "Ссылка должна предшествовать " + repr(tag))
    if item.func() == heading {
      assert(pos > previous, message: "Нарушен порядок ссылок на приложения у " + repr(tag))
      previous = pos
    } else {
      assert(loc.page() <= refs.at(pos).location().page() + 1,
        message: "Объект дальше следующей страницы после ссылки " + repr(tag))
    }
  }
  // Профиль однокнижной НИР. Проверяем состав и порядок структурных элементов.
  // Для одного автора в п. 5.2.2 предусмотрено исключение.
  if research {
    // 6.1.1, 6.2.2–3 и 6.16. Проверяем профиль, а не все правила show автора.
    // https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=10
    assert(active.get().bold-depth == 2,
      message: "Полужирный шрифт в НИР предназначен для заголовков структурных элементов, разделов и подразделов (6.1.1).")
    let citations = query(<g732-citation>).map(item => item.value).flatten().dedup()
    for order in query(<g732-order>) {
      assert(order.value == citations, message: "Записи должны идти по порядку первых отсылок (6.16).")
    }
    let start = query(<g732-abstract-start>)
    let finish = query(<g732-abstract-end>)
    if start.len() == 1 and finish.len() == 1 {
      assert(start.first().location().page() == finish.first().location().page(),
        message: "Текст реферата занимает больше одной страницы (5.3.2.2).")
    }
    let p = counter(page).final().first()
    // 4, 5.5–5.6. Термины не входят в число условных обозначений.
    // 5.6.2–5.6.3 не регулируют случай ровно трёх обозначений.
    // https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=9
    for part in query(<g732-symbol-count>) {
      assert(part.value >= 3, message: "При одном или двух обозначениях поясните их при первом упоминании (5.6.3).")
    }
    let separate = ("ТЕРМИНЫ И ОПРЕДЕЛЕНИЯ", "ПЕРЕЧЕНЬ СОКРАЩЕНИЙ И ОБОЗНАЧЕНИЙ")
    let combined = "ОПРЕДЕЛЕНИЯ, ОБОЗНАЧЕНИЯ И СОКРАЩЕНИЯ"
    let included = separate.filter(name => name in seen)
    if combined in seen {
      assert(included.len() == 0, message: "Выберите общий или раздельные перечни (5.6.2).")
      included.push(combined)
    }
    let required = ("РЕФЕРАТ",)
    if p > 10 or "СОДЕРЖАНИЕ" in seen { required.push("СОДЕРЖАНИЕ") }
    required += included + ("ВВЕДЕНИЕ", "ЗАКЛЮЧЕНИЕ")
    if query(<g732-list>).len() > 0 { required.push("СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ") }
    let prev = -1
    for name in required {
      let i = seen.position(x => x == name)
      assert(i != none and seen.filter(x => x == name).len() == 1, message: "Нужен один раздел " + name)
      assert(i > prev, message: "Нарушен порядок разделов у " + name)
      prev = i
    }
    let intro = titles.find(x => x.body.func() == text and upper(x.body.text) == "ВВЕДЕНИЕ")
    let end = titles.find(x => x.body.func() == text and upper(x.body.text) == "ЗАКЛЮЧЕНИЕ")
    assert(query(selector(heading).after(intro.location()).before(end.location())).any(x => x.numbering != none),
      message: "Не найден раздел основной части между введением и заключением.")
    assert(titles.first().location().page() > 1, message: "Перед первым элементом нужен титул.")
  }
}
