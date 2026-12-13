#import "../../lib.typ": *
#import "../atlas/data.typ": topic, summary

// Замените условные страницы на mirea.form-page(read("...", encoding: none)).
#show: mirea.study.with(
  title: align(center)[
    РТУ МИРЭА \
    #mirea.iit.institute \
    #mirea.iit.department
    #v(1fr)
    *ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА* \
    #mirea.iit.program \
    #topic
    #v(1fr)
    Учебная демонстрация. Место для бланка кафедры.
    #v(1fr)
    Москва 2026
  ],
  assignment: [
    #align(center)[*ЗАДАНИЕ*]
    В этом примере вместо подписанного листа задания приведены условия расчёта.
    В рабочем документе сюда вставляют выданный бланк.

    Сравнить две оценки общей доли успехов в сериях разного объёма.
    Установить, при каких условиях результаты совпадают.
  ],
)
#mirea.annotation(summary)
#mirea.bachelor-contents()
#include "../atlas/body.typ"
#check-report(research: false)
