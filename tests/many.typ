#import "../lib.typ": *
#show: report.with(title-page:false)
#contents()
#for i in range(1, 25) {
  [#heading(level:1)[Сравнение распределений #i #("А " * i)конец] #label("head" + str(i))]
  [Ссылка на приложение~#ref(label("app"+str(i))) и подраздел~#ref(label("sub"+str(i))).]
  parbreak()
  for k in range(26) {
    par[Повторяющийся абзац с текстом #k.]
  }
  [#heading(level:2)[Пропуск #i #("Слово " * calc.rem(i,10))конец] #label("sub" + str(i))]
  [Текст на другой странице.]
}
#for i in range(1, 30) {
  [#appendix(status:"обязательное")[Набор данных #i] #label("app" + str(i))]
  [Рисунок~#ref(label("img"+str(i))) и формула~#ref(label("eq"+str(i))).]
  [#illustration(caption:[Круг],circle(radius:4mm)) #label("img"+str(i))]
  [$ x = #i $ #label("eq"+str(i))]
}
