"""Lexical delimiter regression only, NOT a Dart parser or Flutter analyzer."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


def check_delimiters(text):
    """Scan code, nested comments, raw/triple strings and ${...} expressions."""
    pairs = {'(': ')', '[': ']', '{': '}'}
    n = len(text)

    def fail(i, message):
        raise ValueError(f'line {text.count(chr(10), 0, i) + 1}: {message}')

    def string(i, raw=False):
        if raw:
            i += 1
        quote = text[i] * (3 if text.startswith(text[i] * 3, i) else 1)
        i += len(quote)
        while i < n:
            if text.startswith(quote, i):
                return i + len(quote)
            if not raw and text[i] == '\\':
                i += 2
            elif not raw and text.startswith('${', i):
                i = code(i + 2, '}')
            else:
                i += 1
        fail(i, 'unterminated string')

    def code(i, end=None):
        while i < n:
            ch = text[i]
            if text.startswith('//', i):
                stop = text.find('\n', i)
                i = n if stop == -1 else stop + 1
            elif text.startswith('/*', i):
                depth = 1
                i += 2
                while i < n and depth:
                    if text.startswith('/*', i):
                        depth += 1
                        i += 2
                    elif text.startswith('*/', i):
                        depth -= 1
                        i += 2
                    else:
                        i += 1
                if depth:
                    fail(i, 'unterminated comment')
            elif ch in "'\"":
                i = string(i)
            elif ch == 'r' and i + 1 < n and text[i + 1] in "'\"":
                i = string(i, raw=True)
            elif ch in pairs:
                i = code(i + 1, pairs[ch])
            elif ch in pairs.values():
                if ch != end:
                    fail(i, f'unexpected {ch}; expected {end}')
                return i + 1
            else:
                i += 1
        if end is not None:
            fail(i, f'missing {end}')
        return i

    code(0)


class ReleaseV911(unittest.TestCase):
    def test_dart_delimiter_regression_in_all_source_and_test_files(self):
        for folder in ['lib', 'test']:
            for path in sorted((ROOT / folder).rglob('*.dart')):
                with self.subTest(file=str(path.relative_to(ROOT))):
                    check_delimiters(path.read_text(encoding='utf-8'))

    def test_lexical_check_detects_original_failure_patterns(self):
        for invalid in [
            'TextField(decoration: InputDecoration(suffixIcon: IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: "#fff"))))), onChanged: fromHex)',
            'showDialog(builder: (_) => WalletDialog(onSave: () {}))]);',
        ]:
            with self.assertRaises(ValueError):
                check_delimiters(invalid)
        check_delimiters('TextField(decoration: InputDecoration(suffixIcon: IconButton(onPressed: () => Clipboard.setData(ClipboardData(text: "#fff")))), onChanged: fromHex)')
        check_delimiters('showDialog(builder: (_) => WalletDialog(onSave: () {}));')


if __name__ == '__main__':
    unittest.main(verbosity=2)
