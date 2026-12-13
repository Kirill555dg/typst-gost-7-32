# ГОСТ 7.32-2017 для Typst

[Атлас на 16 листах](_files/atlas.pdf) показывает вёрстку отчёта. В [указателе страниц](atlas.md) можно найти исходный файл каждого элемента. Для сравнения оформления откройте [каталог вариантов](samples.md).

{% note info "Как выбрать правила" %}

Для отчёта о НИР начните с [карты стандарта](rules.md). Для учебной работы сверьте выданную форму и методичку. Порядок приёма курсовой и выпускной работы различается. [Профиль РТУ МИРЭА](mirea.md) добавляет только явно подключённые элементы.

{% endnote %}

## Установка

На macOS или Linux понадобятся Typst 0.14.2 и Times New Roman. Исходники и тесты находятся на [GitHub](https://github.com/Kirill555dg/typst-gost-7-32).

```sh
git clone --branch v0.2.0 https://github.com/Kirill555dg/typst-gost-7-32.git
cd typst-gost-7-32
./install.sh
typst compile --root . examples/atlas/report.typ atlas.pdf
```

Пакет устанавливается локально. Старая версия gost-732 0.1.0 остаётся доступной установленным проектам. Для миграции поменяйте импорт в копии документа и [сравните результаты](checks.md). Если проект импортировал внутренние файлы, перейдите на экспортируемые функции.

## Два способа подключения

{% list tabs %}

- Отчёт о НИР

  ```typ
  #import "@local/gost-7-32:0.2.0": *
  #show: report
  ```

  Вставьте титул, реферат, содержание и текст. В конце поставьте `#check-report()`. Полный порядок приведён в [руководстве](authoring.md).

- Документ с готовым бланком

  ```typ
  #import "@local/gost-7-32:0.2.0": *
  #show: mirea.study.with(title: mirea.form-page(read("title.pdf", encoding: none)))
  ```

  Для проверки общих правил без состава НИР используйте `#check-report(research: false)`.

{% endlist %}

[Научный доклад](https://kirill555dg.github.io/typst-defense-slides/) и [сравнение PDF и экспорт для Office](https://kirill555dg.github.io/pdf-proof/) работают отдельно.
