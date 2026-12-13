#import "../../lib.typ": mirea
#import "../atlas/data.typ": topic, errors, batches
#import "cover.typ": fields, reviewer
#let task = mirea.assignment-2026(
  topic, ..fields, reviewer: reviewer,
  materials: [Журнал ошибок в двух сериях по #errors.len() пакетов из #batches.first() и #batches.last() запросов.],
  questions: (
    [Рассчитать долю успешных запросов в каждой серии.],
    [Сопоставить среднее арифметическое долей с общей долей успешных запросов.],
    [Представить результаты в таблице и объяснить влияние объёма серий на итоговую оценку.],
  ),
)
