# /// script
# requires-python = ">=3.10"
# dependencies = ["pdfplumber>=0.11,<0.12", "pypdf>=5,<8"]
# ///
"""Из корня пакета запустите uv run tests/check.py. Файлы создаются во временной копии."""
from pathlib import Path
import re
import shutil
import subprocess as sp
import tempfile

import pdfplumber
import test_profiles
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parents[1]
MM = 72 / 25.4
RIGHT = 195 * MM


def build(src, expected_error=None):
    out = src.with_suffix(".pdf")
    result = sp.run(["typst", "compile", "--root", str(src.parents[1]), str(src), str(out)],
                    capture_output=True, text=True)
    if expected_error is not None:
        assert result.returncode and expected_error in result.stderr, result.stderr
        return
    assert not result.returncode and not result.stderr.strip(), result.stderr
    return out


def close(x, expected, tolerance=0.25):
    assert abs(x - expected) < tolerance, (x, expected)


def text(pdf):
    return sp.check_output(["pdftotext", "-layout", str(pdf), "-"], text=True).split("\f")[:-1]


def geometry(files):
    for name, file in files.items():
        with pdfplumber.open(file) as pdf:
            for i, p in enumerate(pdf.pages, start=1):
                close(p.width, 210 * MM)
                close(p.height, 297 * MM)
                ink = [c for c in p.chars if c["text"].strip()]
                assert ink, (name, i, "Пустая страница")
                assert min(c["x0"] for c in ink) >= 30 * MM - 0.5, (name, i, "Левое поле")
                assert max(c["x1"] for c in ink) <= RIGHT + 0.5, (name, i, "Правое поле")
                nums = [w for w in p.extract_words() if w["top"] > p.height - 19 * MM]
                if name in ("report", "mirea") and i == 1:
                    assert not nums
                else:
                    assert [w["text"] for w in nums] == [str(i)], (name, i, nums)
                    close((nums[0]["x0"] + nums[0]["x1"]) / 2, (30 + 165 / 2) * MM)
                if name == "report":
                    assert all(c["size"] >= 11.99 for c in ink)
                    assert all(c["non_stroking_color"] in (0, (0,), (0, 0, 0), None) for c in ink)
                    if i == 4:
                        rows = p.extract_text_lines()
                        assert "TimesNewRoman" in rows[1]["chars"][0]["fontname"].replace(" ", "")
                        close(rows[1]["x0"], 42.5 * MM)
                        close(rows[2]["x0"], 30 * MM)
                        close(rows[2]["top"] - rows[1]["top"], 21)
                        close(rows[1]["chars"][0]["size"], 14)
                        close(rows[0]["top"], 20 * MM, 1)
    with pdfplumber.open(files["many"]) as pdf:
        lines = [row for p in pdf.pages[:3] for row in p.extract_text_lines() if "..." in row["text"]]
        assert len(lines) == 77, len(lines)
        for row in lines:
            close(row["x1"], RIGHT)
    with pdfplumber.open(files["stress"]) as pdf:
        rows = pdf.pages[0].extract_text_lines()
        for i in (2, 4, 7):
            expected = next(c["x0"] for c in rows[i]["chars"] if c["text"].isalpha())
            close(rows[i + 1]["x0"], expected)
            close(rows[i + 1]["top"] - rows[i]["top"], 21)


def semantics(files):
    pages = text(files["report"])
    assert len(pages) == 9
    assert "9 с., 1 кн., 2 рис., 1 табл., 1 источн., 1 прил." in pages[1]
    for i, heading in enumerate(("РЕФЕРАТ", "СОДЕРЖАНИЕ", "ВВЕДЕНИЕ", "1 Метод",
                                "2 Сопоставление", "ЗАКЛЮЧЕНИЕ", "СПИСОК", "ПРИЛОЖЕНИЕ А"), 1):
        assert pages[i].strip().startswith(heading), (i, pages[i][:80])
    assert "Приложение А (справочное)" in pages[2]
    assert "Рисунок А.1" in pages[8] and "формуле (1)" in pages[4]
    assert "таблице 1" in pages[5] and "рисунке 1" in pages[5]
    stress = " ".join(" ".join(text(files["stress"])).split())
    for term in ("раздел А.1", "А.1.1", "(А.1)", "(Б.1)", "таблицы А.1 и Б.1", "Заключение"):
        assert term in stress, term
    assert "А.0.1" not in stress
    def bookmarks(outline):
        for x in outline:
            if isinstance(x, list):
                yield from bookmarks(x)
            else:
                yield x.title
    assert "А.1 Важные данные" in bookmarks(PdfReader(files["stress"]).outline)
    pages = text(files["details"])
    assert "1.1 Начало" in pages[4] and "1.2 Конец" in pages[4]
    assert len(pages) > 5
    for i, pg in enumerate(pages[4:]):
        assert ("Продолжение таблицы 1" if i else "Таблица 1 —") in pg
        assert "Номер" in pg and "Значение" in pg
    assert list(map(int, re.findall(r"Строка (\d+)", "".join(pages)))) == list(range(1, 101))
    cite = text(files["citations"])
    assert "[1, с. 17]" in cite[0] and "[2; 1]" in cite[0] and "[3]" in cite[2]
    assert "1. Первая" in cite[1] and "3. Третья" in cite[1] and "Неиспользованная" not in cite[1]
    pdf = PdfReader(files["citations"])
    for i, count in [(0, 6), (2, 1)]:
        links = [a.get_object() for a in pdf.pages[i]["/Annots"]]
        assert len(links) == count
        assert all(a["/Dest"][0].idnum == pdf.pages[1].indirect_reference.idnum for a in links)
    print("Проверены геометрия, перенесённые строки, 77 записей содержания, 100 строк таблицы и ссылки.")


def fixtures(root):
    source = root / "tests" / "case.typ"
    sample = (root / "examples" / "report.typ").read_text()
    source.write_text(sample.replace("  city:", "  continuation: ((position:[Сотрудник], name:[И. О. Фамилия]),),\n  city:"))
    more = text(build(source))
    assert len(more) == 10 and "Продолжение титульного листа" in more[1]
    assert not more[1].strip().endswith("2") and more[2].strip().endswith("3")
    source.write_text('''#import "../lib.typ": *
#show: mirea.study.with(title: mirea.form-page(read("../examples/mirea.pdf", encoding: none)))
#mirea.annotation("Условные данные")
#mirea.bachelor-contents()
= Решение
Пример.''')
    assert text(build(source))[1].strip().endswith("2")
    source.write_text(source.read_text().replace('"Условные данные"', '"слово " * 151'))
    build(source, "150 слов")
    variants = [
        ('"запрос", "обработка данных", ', '', '5–15'),
        ('#cite-source("http")', '#cite-source("unknown")', 'Не найден источник'),
        ('~@errors', '', 'Нет ссылки на'),
        ('= Метод расчёта', '= Метод расчёта.', 'Точка в конце'),
        ('#section[Заключение]', '#section[Итоги]', 'Нужен один раздел'),
        ('status: "справочное"', 'status: none', 'статус приложения'),
        ('#contents()', '#contents()\n#pagebreak()\nА\n#pagebreak()\nБ\n#pagebreak()\nВ', None),
        ('Объект исследования', '#lorem(900) Объект исследования', 'Текст реферата'),
        ('== Критерий успеха', '=== Критерий успеха', 'Нарушена иерархия'),
        ('#contents()', '#pagebreak()\nА\n#pagebreak()\nБ\n#pagebreak()\nВ', 'СОДЕРЖАНИЕ'),
    ]
    for old, new, diagnostic in variants:
        assert old in sample
        source.write_text(sample.replace(old, new))
        build(source, diagnostic)
    print("Продолжение титула и проверка вариантов:", len(variants))


def main():
    if not __debug__:
        raise SystemExit("Запустите без -O для проверки утверждений.")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for name in ("core", "profiles", "examples", "tests"):
            shutil.copytree(ROOT / name, root / name, ignore=shutil.ignore_patterns("*.pdf"))
        shutil.copy(ROOT / "lib.typ", root / "lib.typ")
        files = {f.stem: build(f) for d in ("examples", "tests") for f in (root / d).glob("*.typ")}
        geometry(files)
        semantics(files)
        fixtures(root)
        test_profiles.check(root)


if __name__ == "__main__":
    main()
