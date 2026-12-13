#import "../../lib.typ": *
#import "pkss.typ": rules

#let single = sys.inputs.at("compact", default: "no") == "yes"
#let doc = profile(rules, heading-leading: if single { 0em } else { 0.5em })
#show: report.with(style: doc, title-page: false)

= Сравнение долей успешных ответов при объединении двух серий разного объёма
#import "../atlas/data.typ": result, pooled
В таблице~@sample приведены учебные данные. Вторая серия меньше первой, поэтому простое среднее процентов даёт искажённую оценку.

#data-table(caption: [Число успешных ответов в каждой серии и соответствующий объём наблюдений],
  columns: (1fr, 1fr, 1fr),
  header: ([Серия], [Число запросов], [Число успешных ответов]),
  ..result.map(r => (r.name, str(r.total), str(r.ok))).flatten(),
) <sample>

Доля успехов в общей совокупности составляет #pooled~%.
#check-report(research: false)
