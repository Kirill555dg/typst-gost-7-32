#import "../../lib.typ": *
// Для автономной сборки используем изготовленный нами учебный бланк.
#let sheet = read("../../docs/_files/mirea.pdf", encoding: none)
#show: mirea.study.with(title: mirea.form-page(sheet, page-number: 1))
#section[Проверка бланка]
Первая страница встроена из PDF целиком без повторного наложения полей.
Здесь продолжается нумерация записки.
