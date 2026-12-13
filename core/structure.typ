// ГОСТ 7.32-2017, 5.4, 6.2–6.4, 6.13 и 6.17.
// https://online-edu.mirea.ru/mod/resource/view.php?id=823509
// Скан официального издания с печатной разбивкой по страницам:
// https://mpei.ru/Science/ScienceDocuments/Documents/0_GOST_7.32-2017.pdf#page=11
#let app = state("g732-appendix", none)
#let letters = "АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ".clusters()
#let app-count = counter("g732-apps")
#let section(body, outlined: true) = heading(
  level: 1, numbering: none, outlined: outlined, body,
)

// 6.17.3–7. Обозначение даёт счётчик. Статус задаёт автор, так как
// это свойство документа, а не порядкового номера. Храним его в заголовке.
#let appendix(body, status: none) = {
  assert(type(status) == str and status.trim() != "", message: "Укажите статус приложения для содержания.")
  heading(level: 1, numbering: none, supplement: metadata(status), body)
}

#let is-app(it) = type(it.supplement) == content and it.supplement.func() == metadata

#let section-number(it) = {
  let loc = it.location()
  let group = app.at(loc)
  let parts = counter(heading).at(loc)
  // После заголовка приложения первый вложенный уровень == даёт (0, 1).
  // Раздел А.1 не должен получать искусственный нулевой раздел.
  if group != none and parts.len() > 1 and parts.first() == 0 { parts = parts.slice(1) }
  let number = parts.map(str).join(".")
  if is-app(it) {
    let n = query(selector(heading).before(loc, inclusive: true)).filter(is-app).len()
    if n <= letters.len() { letters.at(n - 1) } else { str(n - letters.len()) }
  } else if it.numbering == none { it.body } else if group == none { number } else { group + "." + number }
}

#let headings(it, cfg) = {
  if it.level == 1 { pagebreak(weak: true) }
  if is-app(it) {
    app-count.step()
    context app.update(section-number(it))
    counter(heading).update(0)
    for kind in (image, table, raw) { counter(figure.where(kind: kind)).update(0) }
    counter(math.equation).update(0)
  }
  set text(size: cfg.size, weight: if it.level <= cfg.bold-depth { "bold" } else { "regular" }, hyphenate: false)
  set par(first-line-indent: 0pt, justify: false, leading: cfg.heading-leading)
  // 6.2.1, 6.2.3. Сохраняем семантику heading и закладки PDF.
  block(width: 100%, sticky: true, breakable: false, above: cfg.heading-gap, below: cfg.heading-gap, {
    if is-app(it) {
      align(center)[ПРИЛОЖЕНИЕ~#context section-number(it) \ #it.body]
    } else if it.numbering == none {
      align(center, upper(it.body))
    } else {
      align(left)[#h(cfg.indent)#context section-number(it) #it.body]
    }
  })
}

// 5.4.1 и 6.13. Два знака в пропорциональной гарнитуре здесь означают
// две цифры. Висячий отступ зависит от ширины номера, включая «10.12».
// Заголовок приложения при переносе продолжается с начала обозначения.
#let contents(title: [Содержание]) = {
  section(title, outlined: false)
  context {
    set text(hyphenate: false)
    set align(left)
    set par(first-line-indent: 0pt, justify: false)
    let step = measure([00]).width
    for it in query(heading.where(outlined: true)) {
      let loc = it.location()
      let prefix = if it.numbering == none { [] } else { [#section-number(it)] }
      let name = if is-app(it) {
        [Приложение~#section-number(it) (#it.supplement.value) #it.body]
      } else { it.body }
      let offset = if is-app(it) { 0pt } else { step * (it.level - 1) }
      let width = if it.numbering == none { 0pt } else { measure(prefix + h(0.25em)).width }
      block(width: 100%, inset: (left: offset), breakable: false, spacing: par.leading, {
        let page-number = counter(page).at(loc).first()
        grid(
          columns: (1fr, auto), column-gutter: 0.25em, align: left + bottom,
          par(hanging-indent: width)[#link(loc)[#prefix#if it.numbering != none { h(0.25em) }#name~#text("...")#box(width: 1fr, height: 1em, baseline: 0.2em, repeat[.])]],
          link(loc, str(page-number)),
        )
      })
    }
  }
}

// 6.4.6. Если нужна ссылка на элемент, используем букву со скобкой.
#let alphabetic(..items) = {
  assert(items.pos().len() <= letters.len(), message: "Для длинного перечня используйте цифровую нумерацию.")
  enum(numbering: n => lower(letters.at(n - 1)) + ")", ..items.pos())
}

// 6.4.1–3. Все пункты без заголовков одного уровня передаются вместе.
// Это позволяет убрать номер единственного пункта, не читая соседние абзацы.
#let points(..items) = context {
  let parts = items.pos()
  assert(parts.len() > 0, message: "Добавьте хотя бы один пункт.")
  let parents = query(selector(heading).before(here()))
  assert(parents.len() > 0, message: "Перед points нужен нумерованный раздел.")
  let nearest = parents.last()
  // 6.4.5–6. После подпункта идут перечисления. Не создаём пятый уровень.
  assert(nearest.level < 4, message: "Внутри подпункта используйте перечисление (6.4.6).")
  assert(nearest.numbering != none, message: "Пункты требуют номер родительского раздела.")
  let prefix = section-number(nearest)
  for (i, body) in parts.enumerate() {
    par[#if parts.len() > 1 [#prefix.#(i + 1)~]#body]
  }
}
