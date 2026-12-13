#import "../../lib.typ": *
#show: report.with(title-page: false)
= Разметка исходного текста
Встроенное имя функции `success_rate` сохраняет моноширинное начертание. При корректном числе испытаний доля выражена отношением числа успехов к общему объёму. Пример без нумерации приведён ниже.

#let snippet = "def success_rate(k, n):\n    if n <= 0:\n        raise ValueError(n)\n    return k / n"
#code-block(snippet, lang: "python", frame: false)

Короткая распечатка с рамкой показана на рисунке~@printing.
#code-figure(snippet, caption: [Вычисление доли успехов], lang: "python") <printing>

В следующем блоке задан экранный режим. Подсветка зависит от языка и не обязана применяться при печати.
#code-block(lang: "python", highlight: true)[
```
def success_rate(k, n):
    if n <= 0:
        raise ValueError(n)
    return k / n
```
]
#check-report(research: false)
