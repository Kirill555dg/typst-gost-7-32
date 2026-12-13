#import "../../core/lib.typ": *
#show: report.with(title-page: false)
#contents()
= Пример большого приложения
Группы наблюдений сопоставлены в приложении~@wide.
#[
  #set page(paper: "a3", flipped: true)
  #appendix(status: "справочное")[Сводка по группам наблюдений] <wide>
  В таблице~@big приведены вымышленные значения для демонстрации широкой полосы набора.

  #data-table(columns: 13, caption: [Число наблюдений за двенадцать месяцев],
    header: ([Серия], [Январь], [Февраль], [Март], [Апрель], [Май], [Июнь], [Июль], [Август], [Сентябрь], [Октябрь], [Ноябрь], [Декабрь]),
    ..range(1, 21).map(i => ([#i], ..range(12).map(m => str(100 + i + m)))).flatten()) <big>
]
#check-report(research: false)
