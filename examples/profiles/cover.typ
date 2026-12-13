#import "../../lib.typ": mirea
#import "../atlas/data.typ": topic

// Условные реквизиты для обоих бланков. В сдаваемом документе передайте
// байты герба и реальные реквизиты. Параметр sample нужен только демоверсии.
#let path = sys.inputs.at("emblem", default: none)
#let fields = (
  kind: sys.inputs.at("kind", default: "work"),
  subject: [Методы анализа данных], author: [Иванов И. И.], group: [ХХ-00-00],
  emblem: if path != none { read(path, encoding: none) },
  sample: path == none,
)
#let reviewer = [Петров П. П.]
#let cover = mirea.course-2026(topic, ..fields, reviewer: [#reviewer, доцент, канд. техн. наук])
