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
