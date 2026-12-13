"""Проверки готовых PDF. Вызываются из tests/check.py в его временной копии."""
import json
import re
import shutil
import subprocess as sp
from pathlib import Path

import pdfplumber
from pypdf import PdfReader


MM = 72 / 25.4
LEFT = 30 * MM
RIGHT = 195 * MM


def _near(actual, expected):
    assert abs(actual - expected) < 0.25, (actual, expected)


def _build(root, src, *options, error=None):
    dst = src.with_suffix(".pdf")
    if options:
        dst = src.with_name(src.stem + "-variant.pdf")
    result = sp.run(["typst", "compile", "--root", str(root), *options, str(src), str(dst)],
                    text=True, capture_output=True)
    if error is not None:
        assert result.returncode and error in result.stderr, (src, error, result.stderr)
    else:
        assert not result.returncode and not result.stderr.strip(), (src, result.stderr)
    return dst


def _pages(path):
    return sp.check_output(["pdftotext", "-layout", str(path), "-"], text=True).split("\f")[:-1]


def _bookmarks(outline):
    for entry in outline:
        if isinstance(entry, list):
            yield from _bookmarks(entry)
        else:
            yield entry


def _contents(path, pages):
    """Сверяем печатный номер, адрес клика по нему и адрес закладки."""
    index = next(i for i, t in enumerate(pages) if t.strip().startswith(("СОДЕРЖАНИЕ", "ОГЛАВЛЕНИЕ")))
    toc = pages[index]
    reader = PdfReader(path)
    bookmarks = list(_bookmarks(reader.outline))
    printed = [int(n) for n in re.findall(r"\.{3,}\s*(\d+)", toc)]
    targets = [reader.get_destination_page_number(m) + 1 for m in bookmarks]
    assert printed == targets and len(printed) > 10, (path, printed, targets)
    ids = {p.indirect_reference.idnum: i for i, p in enumerate(reader.pages, 1)}
    named = reader.named_destinations
    clicks = []
    for annotation in reader.pages[index]["/Annots"]:
        link = annotation.get_object()
        if abs(link["/Rect"][2] - RIGHT) > 0.25:
            continue
        dest = link["/Dest"]
        if isinstance(dest, str):
            clicks.append(reader.get_destination_page_number(named[dest]) + 1)
        else:
            clicks.append(ids[dest[0].idnum])
    assert clicks == targets, (path, clicks, targets)
    titles = {m.title: n for m, n in zip(bookmarks, targets)}
    assert "А.1 Исходные данные" in titles and "Б.1 Разность оценок" in titles
    assert "Приложение А (справочное)" in toc and "Приложение Б (справочное)" in toc
    assert not any(t.startswith(("А.0.", "Б.0.")) for t in titles)
    return titles


def _line_step(rows, prefix, expected):
    i = next(i for i, r in enumerate(rows) if r["text"].startswith(prefix))
    _near(rows[i+1]["top"] - rows[i]["top"], expected)


def _atlas(path, kind):
    pages = _pages(path)
    index = _contents(path, pages)
    if kind == "atlas":
        assert "Продолжение титульного листа" in pages[1]
        assert pages[2].strip().startswith("СПИСОК ИСПОЛНИТЕЛЕЙ")
        assert f"{len(pages)} с., 1 кн., 3 рис., 2 табл., 4 источн., 2 прил." in pages[3]
    else:
        assert "о НИР" not in "".join(pages)
    if kind == "bachelor":
        assert pages[1].strip().startswith("ЗАДАНИЕ")
        assert pages[2].strip().startswith("АННОТАЦИЯ")
        assert pages[3].strip().startswith("ОГЛАВЛЕНИЕ")
    assert "Продолжение таблицы А.1" in pages[index["А.2 Проверка полноты"] - 1]
    assert "(Б.1)" in pages[index["Б.1 Разность оценок"] - 1]
    compact = kind == "compact"
    with pdfplumber.open(path) as pdf:
        first = pdf.pages[index["1.1 Единица наблюдения"] - 1].extract_text_lines()
        _line_step(first, "1 Условия проверки", 14 if compact else 21)
        page = pdf.pages[index["3.1 Сводка по сериям"] - 1]
        rows = page.extract_text_lines()
        _line_step(rows, "Таблица 1 —", 14)
        _line_step(rows, "Рисунок 1 —", 14)
        # Вторая графа узкая. Выделяем её заголовок отдельно от соседних граф.
        words = page.extract_words()
        top = next(w for w in words if w["text"] == "Число")
        bottom = next(w for w in words if w["text"] == "запросов" and w["top"] > top["top"])
        _near((bottom["x0"] + bottom["x1"]) / 2, (top["x0"] + top["x1"]) / 2)
        _near(bottom["top"] - top["top"], 12 if compact else 18)


def _window(files):
    """Изоляция переменной. На обеих страницах меняется только шаг заголовка."""
    for name, step in (("window", 21), ("window-compact", 14)):
        with pdfplumber.open(files[name]) as pdf:
            assert len(pdf.pages) == 1
            rows = pdf.pages[0].extract_text_lines()
            _near(rows[0]["x0"], 42.5 * MM)
            _near(rows[1]["x0"], LEFT)
            _line_step(rows, "1 Сравнение", step)
            _line_step(rows, "В таблице", 21)
            _line_step(rows, "Таблица 1 —", 14)
    assert _pages(files["window"]) == _pages(files["window-compact"])


def _code(files):
    for name, font, modes in (("listings", "CourierNew", (False, True, False)),
                              ("inline", "DejaVuSansMono", (False, False, True))):
        with pdfplumber.open(files[name]) as pdf:
            page = pdf.pages[0]
            rows = page.extract_text_lines()
            starts = [i for i, r in enumerate(rows) if r["text"].startswith("def ")]
            assert len(starts) == len(modes)
            for i, color in zip(starts, modes):
                code = rows[i:i+4]
                chars = [c for r in code for c in r["chars"] if c["text"].strip()]
                assert all(font in c["fontname"].replace(" ", "") for c in chars)
                assert all(abs(c["size"] - 12) < 0.1 for c in chars)
                colors = {c["non_stroking_color"] for c in chars}
                if color:
                    assert len(colors) > 1, (name, i, colors)
                else:
                    assert colors <= {None, 0, (0,), (0, 0, 0)}, (name, i, colors)
                for a, b in zip(code, code[1:]):
                    _near(b["top"] - a["top"], 12)
                framed = any(r["stroke"] and r["top"] < code[0]["top"] < r["bottom"] for r in page.rects)
                _near(code[0]["x0"], LEFT + (6 if framed else 0))
                assert framed == (i != starts[-1 if name == "listings" else 0])
    pages = _pages(files["listings"])
    assert len(pages) >= 3 and "Листинг А.1 —" in pages[1]
    assert all(p.strip().startswith("Продолжение листинга А.1") for p in pages[2:])
    # Извлекаем только строки текста программы. Числа колонтитулов сюда не входят.
    with pdfplumber.open(files["listings"]) as pdf:
        chunks = [line["text"] for pg in pdf.pages[1:] for line in pg.extract_text_lines()
                  if "CourierNew" in line["chars"][0]["fontname"].replace(" ", "")]
        assert json.loads("\n".join(chunks)) == list(range(90))


def _other(files):
    with pdfplumber.open(files["a3"]) as pdf:
        assert len(pdf.pages) == 3
        for i, page in enumerate(pdf.pages):
            _near(page.width, (420 if i == 2 else 210) * MM)
            _near(page.height, 297 * MM)
        assert pdf.pages[-1].extract_text_lines()[-1]["text"] == "3"
    with pdfplumber.open(files["controls"]) as pdf:
        page = pdf.pages[-1]
        rows = page.extract_text_lines()
        assert "LibertinusSerif" in rows[0]["chars"][0]["fontname"].replace(" ", "")
        _near(rows[0]["chars"][0]["size"], 13)
        _line_step(rows, "1 Сравнение", 13)
        assert all(abs(line["linewidth"] - 0.8) < 0.01 for line in page.lines) and page.lines
    sheets = _pages(files["form"])
    assert len(sheets) == 2 and "МИНОБРНАУКИ" in sheets[0] and sheets[1].strip().endswith("2")
    volume = _pages(files["volume"])
    assert "Книга 1" in volume[0] and "120 с., 2 кн., 8 рис., 7 табл." in volume[1]


def check(root: Path):
    # Создаём автономный тестовый бланк из того же примера, что и tests/check.py.
    sheet = root / "docs" / "_files" / "mirea.pdf"
    sheet.parent.mkdir(parents=True, exist_ok=True)
    example = root / "examples" / "mirea.pdf"
    if not example.exists():
        _build(root, example.with_suffix(".typ"))
    shutil.copyfile(example, sheet)
    sources = root / "examples" / "profiles"
    names = ("a3", "bachelor", "compact", "controls", "course", "form", "inline", "listings", "volume", "window")
    files = {name: _build(root, sources / f"{name}.typ") for name in names}
    files["atlas"] = _build(root, root / "examples" / "atlas" / "report.typ")
    files["window-compact"] = _build(root, sources / "window.typ", "--input", "compact=yes")
    for kind in ("atlas", "bachelor", "course", "compact"):
        _atlas(files[kind], kind)
    _terms(root, files["atlas"])
    _text_and_links(root, sources)
    _window(files)
    _code(files)
    _other(files)
    grouped = sources / "groups.typ"
    groups = _pages(_build(root, grouped))
    assert "[3, с. 9]" in groups[0] and "[1; 3]" in groups[0]
    assert "Протоколы и адресация" in groups[1] and "Форматы данных" in groups[1]
    trial = sources / "invalid-groups.typ"
    for old, new, diagnostic in (
        ("minimum: 4", "minimum: 40", "Требуется не менее 40"),
        ('"csv", "json"', '"csv", "uri"', "Повторная классификация"),
        ('"csv", "json"', '"csv",', "Не указан раздел"),
    ):
        trial.write_text(grouped.read_text().replace(old, new))
        _build(root, trial, error=diagnostic)
    for kind, fragment in (("work", "КУРСОВАЯ РАБОТА"), ("project", "КУРСОВОЙ ПРОЕКТ")):
        forms = _pages(_build(root, sources / "cover-2026.typ", "--input", "kind=" + kind))
        assert len(forms) == 2 and fragment in forms[0] and "ЗАДАНИЕ" in forms[1]
        assert forms[1].strip().endswith("2")
    case = root / "tests" / "profile-error.typ"
    bad = [
        ('#let style = profile(heading-leadding: 0em)', 'Неизвестный параметр профиля heading-leadding'),
        ('#let style = profile(margins: (inside: 20mm))', 'Неизвестное поле margins.inside'),
        ('#code-block("line\\n" + "W" * 110)', 'Строка кода 2 шире блока'),
        ('#raw("W" * 110)', 'Токен кода шире полосы набора'),
    ]
    for code, error in bad:
        case.write_text('#import "../lib.typ": *\n#show: report.with(title-page: false)\n' + code,
                        encoding="utf-8")
        _build(root, case, error=error)
    print("Проверены профили, интервалы, закладки, подсветка, перенос кода, A3 и ошибки настройки.")


def _terms(root, atlas):
    """Два перечня имеют собственные оси, у общего варианта можно задать одну."""
    combined = _build(root, root / "examples/profiles/terms.typ")
    pages = _pages(combined)
    assert len(pages) == 1 and pages[0].strip().startswith("ОПРЕДЕЛЕНИЯ, ОБОЗНАЧЕНИЯ И СОКРАЩЕНИЯ")
    assert "Таблица" not in pages[0]
    with pdfplumber.open(combined) as pdf:
        page = pdf.pages[0]
        assert not page.lines and not page.rects
        words = page.extract_words()
        dashes = [w for w in words if w["text"] == "—"]
        assert len(dashes) == 12
        for dash in dashes:
            _near(dash["x0"], LEFT + 45 * MM + 0.6 * 14)
            start = next(w for w in words if abs(w["top"] - dash["top"]) < 0.2)
            _near(start["x0"], LEFT)
        detail = next(w for w in words if w["text"] == "отношение")
        _near(detail["x0"], dashes[0]["x1"] + 0.4 * 14)
        # Продолжение первой записи начинается под пояснением.
        second = next(w for w in words if abs(w["top"] - detail["top"] - 21) < 0.2)
        _near(second["x0"], detail["x0"])
    pages = _pages(atlas)
    assert pages[5].strip().startswith("ТЕРМИНЫ И ОПРЕДЕЛЕНИЯ")
    assert pages[6].strip().startswith("ПЕРЕЧЕНЬ СОКРАЩЕНИЙ И ОБОЗНАЧЕНИЙ")
    with pdfplumber.open(atlas) as pdf:
        positions = []
        for page in pdf.pages[5:7]:
            dashes = [w for w in page.extract_words() if w["text"] == "—"]
            assert len(dashes) == 6
            positions.append(dashes[0]["x0"])
            for dash in dashes:
                _near(dash["x0"], positions[-1])
        assert positions[0] > positions[1]

    case = root / "tests" / "terms-case.typ"
    sample = (root / "examples/report.typ").read_text()
    table = '#import "../examples/atlas/vocabulary.typ": terms, symbols\n'
    for command, error in (
        ("#glossary(..terms.slice(0, 1))", None),
        ("#abbreviations(..symbols.slice(0, 2))", "При одном или двух обозначениях"),
        ("#abbreviations(..symbols.slice(0, 3))", None),
        ("#definitions(terms: terms, symbols: symbols)", None),
        ("#definitions(terms: terms, symbols: symbols.slice(0, 1))", "При одном или двух обозначениях"),
        ("#glossary(..terms)\n#definitions(terms: terms, symbols: symbols)", "Выберите общий"),
        ("#abbreviations(..symbols)\n#glossary(..terms)", "Нарушен порядок"),
        ("#glossary()", "пустой перечень"),
        ("#glossary(width: 100%, ..terms)", "Ширина первой колонки"),
    ):
        case.write_text(sample.replace("#contents()", "#contents()\n" + table + command))
        _build(root, case, error=error)
    case.write_text('#import "../lib.typ": *\n#show: report.with(title-page: false)\n'
                    '#glossary(([Статья], [#lorem(800) Конец]), width: 25%)')
    pages = _pages(_build(root, case))
    assert len(pages) > 1 and "Конец" in pages[-1]
    print("Проверены совмещённый и раздельные перечни, переносы, число обозначений и порядок.")


def _text_and_links(root, examples):
    levels = _build(root, examples / 'levels.typ')
    with pdfplumber.open(levels) as pdf:
        rows = [line for p in pdf.pages for line in p.extract_text_lines()]
        for start, bold in (
            ("1 Методика", True), ("1.1 Условия", True), ("1.1.1 Испытания", False),
            ("1.2 Обработка", True), ("1.2.1 Подсчёт", False), ("1.2.1.1 Успешные", False),
            ("1.2.1.2 Ошибки", False), ("2 Проверка", True), ("2.1 Число", False),
        ):
            row = next(line for line in rows if line["text"].startswith(start))
            assert all(("Bold" in ch["fontname"]) == bold for ch in row["chars"]), start
    tested = _build(root, examples / "links.typ")
    reader = PdfReader(tested)
    annotations = [a.get_object() for pg in reader.pages for a in pg.get("/Annots", [])]
    assert all(list(a["/Border"]) == [0, 0, 0] for a in annotations)
    targets = {a["/A"]["/URI"] for a in annotations if "/A" in a}
    assert targets == {"https://typst.app/", "https://typst.app/docs/reference/model/link/"}
    internal, = [a for a in annotations if "/Dest" in a]
    assert internal["/Dest"][0].idnum == reader.pages[1].indirect_reference.idnum
    with pdfplumber.open(tested) as pdf:
        assert all(not p.lines and not p.rects for p in pdf.pages)
        assert all(c["non_stroking_color"] in (0, (0,), (0, 0, 0), None)
                   for p in pdf.pages for c in p.chars)
        cited, = [w for w in pdf.pages[0].extract_words(extra_attrs=["fontname"]) if "[1]" in w["text"]]
        assert "Bold" not in cited["fontname"]
        words = pdf.pages[0].extract_words()
        line = next(w for w in words if w["text"] == "Номер")
        assert abs(line["top"] - cited["top"]) < .1
        new = next(w for w in words if w["text"] == "Для")
        _near(new["x0"], LEFT + 12.5 * MM)
        assert new["top"] > line["top"]
    invalid = examples / "rule-error.typ"
    sample = (root / "examples/report.typ").read_text()
    invalid.write_text(sample.replace("../lib.typ", "../../lib.typ").replace("#show: report", "#show: report.with(style: (bold-depth: 3,))"))
    _build(root, invalid, error="Полужирный шрифт")
    invalid.write_text((examples / "levels.typ").read_text().replace("Подсчитывают ответы,",
                       "#points[Первый][Второй]\nПодсчитывают ответы,"))
    _build(root, invalid, error="Внутри подпункта")
    invalid.write_text((examples / "groups.typ").read_text().replace("research: false", "research: true"))
    _build(root, invalid, error="по порядку первых отсылок")
    print("Проверены роли заголовков, абзацы, внутренние переходы и URI в PDF.")
