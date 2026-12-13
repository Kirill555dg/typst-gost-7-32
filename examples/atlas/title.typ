#import "../../lib.typ": research-title, section, contributors
#import "data.typ": topic

// Условные реквизиты. Состав подписантов, степени, должности и номера
// для реальной работы берут из документов организации.
#let team = (
  (position: [Руководитель НИР, заведующий отделом прикладных исследований], name: [А.~А. Фамилия], parts: [@protocol, @aggregate, @results]),
  (position: [Руководитель группы моделирования], name: [Б.~Б. Фамилия], parts: [@protocol]),
  (position: [Руководитель группы проверки ответов], name: [В.~В. Фамилия], parts: [@protocol]),
  (position: [Руководитель группы математического анализа], name: [Г.~Г. Фамилия], parts: [@aggregate]),
  (position: [Руководитель группы обработки результатов испытаний], name: [Д.~Д. Фамилия], parts: [@results]),
  (position: [Руководитель группы визуализации данных], name: [Е.~Е. Фамилия], parts: [@verification]),
  (position: [Руководитель группы проверки расчётов], name: [Ж.~Ж. Фамилия], parts: [@verification]),
  (position: [Инженер], organization: [лаборатория измерений], name: [И.~И. Фамилия], parts: [@verification]),
)
#let stamp(position) = (position: position, name: [И.~О. Фамилия], date: [ДД.ММ.ГГГГ])

#research-title(
  ministry: [Условное ведомство],
  organization: [Учебный центр моделирования информационных систем],
  short: [УЦМИС],
  udc: [не присвоен],
  work-id: [не присвоен],
  report-id: [не присвоен],
  agreement: stamp([Руководитель лаборатории измерений]),
  approval: stamp([Директор учебного центра моделирования]),
  study: [Методы оценки качества веб-сервисов],
  title: topic.replace("в сериях разного объёма", "в сериях разного объёма"),
  stage: 2,
  program: [Учебный пример. Данные вымышлены],
  leaders: team.slice(0, 5),
  continuation: team.slice(5, 7),
  city: [Москва],
  year: 2026,
)

#section(outlined: false)[Список исполнителей]
#contributors(team)
