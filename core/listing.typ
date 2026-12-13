// Это расширение для методичек с собственным типом «Листинг».
// См. docs/code.md. В ГОСТ 7.32-2017 нет такой категории.
// Техническая таблица удерживает рамку и повторяет подпись, сохраняя
// отдельный счётчик raw. Она не прибавляется к числу таблиц в реферате.
#import "profile.typ": active

#let code-block(body, lang: none, frame: auto, highlight: auto, split: false) = context {
  let cfg = active.get()
  let color = if highlight == auto { cfg.highlight } else { highlight }
  let framed = if frame == auto { cfg.code-frame } else { frame }
  let stroke = if framed { cfg.stroke } else { none }
  let pad = if framed { cfg.code-padding } else { 0pt }
  set align(left)
  set text(size: cfg.code-size, font: cfg.code-font, fill: black, hyphenate: false)
  set par(leading: 0pt, spacing: 0pt, justify: false, first-line-indent: 0pt)
  set raw(theme: if color { auto } else { none })
  show raw: set text(size: cfg.code-size, font: cfg.code-font)
  show raw: set par(leading: 0pt, spacing: 0pt)
  show raw.line: set text(size: cfg.code-size, font: cfg.code-font)
  show raw: it => if lang != none and it.lang == none {
    raw(it.text, block: it.block, lang: lang)
  } else { it }
  let code = if type(body) == str { raw(body, block: true, lang: lang) } else { body }
  let frame = block(width: 100%, breakable: split, stroke: stroke, inset: pad, spacing: 0pt, code)
  if split { frame } else {
    layout(area => {
      assert(measure(frame, width: area.width).height <= page.height - cfg.margins.top - cfg.margins.bottom + 0.1pt,
        message: "Блок кода выше страницы. Разбейте его или разрешите перенос split: true для отдельного блока.")
      frame
    })
  }
}
