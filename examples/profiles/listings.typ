#import "../../lib.typ": *
#import "pkss.typ": rules
#show: report.with(style: rules, title-page: false)
= Варианты оформления кода
Короткая функция показана в листинге~@one. Параметр n задаёт число запросов.

#let code = "def rate(k, n):\n    if n <= 0:\n        raise ValueError(\"n\")\n    return k / n"
#listing(code, lang: "python", caption: [Доля успешных ответов]) <one>

В листинге~@two та же функция приведена с подсветкой синтаксиса для экранного просмотра.

#listing(code, lang: "python", highlight: true, caption: [Экранный вариант]) <two>

Вариант без рамки показан в листинге~@three.

#listing(code, lang: "python", frame: false, caption: [Код без рамки]) <three>

Пример продолжения на следующем листе см. в приложении~@more.

#appendix(status: "справочное")[Исходные данные] <more>
В листинге~@json приведены тестовые данные.

#listing(caption: [Набор значений], lang: "json", "[\n" + range(90).map(i => "  " + str(i)).join(",\n") + "\n]") <json>

#check-report(research: false)
