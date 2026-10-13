"""Checks every app/lib/l10n/app_*.arb against the English template.

For each translation:
  - every message in the template is present (no silent English fallback);
  - no message the template does not have;
  - the same placeholders are used (a dropped {count} prints nothing);
  - ICU select/plural messages keep the same argument and the same case
    keys (photo{…} id{…}), so every branch the code can hit exists.

Usage: python tool/check_translations.py   (exit 1 on any problem)
"""
import glob
import io
import json
import os
import re
import sys

L10N = os.path.join(os.path.dirname(__file__), '..', 'app', 'lib', 'l10n')
ICU_HEAD = re.compile(r'^\{(\w+),\s*(select|plural),')


def uses(text, name):
    """Whether [text] uses placeholder [name], plainly or as an ICU argument."""
    return re.search(r'\{' + re.escape(name) + r'[},]', text) is not None


def icu_cases(text):
    """(argument, kind, case keys) of a top-level ICU message, else None."""
    m = ICU_HEAD.match(text)
    if not m:
        return None
    # Case keys are the identifiers (or =N) directly before a '{' at depth 1.
    depth, keys, i = 0, [], 0
    while i < len(text):
        c = text[i]
        if c == '{':
            if depth == 1:
                key = re.search(r'([=\w]+)\s*$', text[:i])
                keys.append(key.group(1) if key else '?')
            depth += 1
        elif c == '}':
            depth -= 1
        i += 1
    return m.group(1), m.group(2), sorted(keys)


def main():
    template = json.load(io.open(os.path.join(L10N, 'app_en.arb'), encoding='utf-8'))
    messages = {k: v for k, v in template.items() if not k.startswith('@')}
    problems = 0
    for path in sorted(glob.glob(os.path.join(L10N, 'app_*.arb'))):
        name = os.path.basename(path)
        if name == 'app_en.arb':
            continue
        arb = json.load(io.open(path, encoding='utf-8'))
        local = {k: v for k, v in arb.items() if not k.startswith('@')}
        missing = sorted(set(messages) - set(local))
        extra = sorted(set(local) - set(messages))
        issues = []
        if missing:
            issues.append(f'missing {len(missing)}: {", ".join(missing[:8])}')
        if extra:
            issues.append(f'not in template: {", ".join(extra[:8])}')
        for key, english in messages.items():
            if key not in local:
                continue
            text = local[key]
            ei, ti = icu_cases(english), icu_cases(text)
            if ei != ti:
                issues.append(f'{key}: ICU shape {ti} != {ei}')
                continue
            declared = template.get('@' + key, {}).get('placeholders', {})
            lost = [p for p in declared if uses(english, p) and not uses(text, p)]
            if lost:
                issues.append(f'{key}: drops placeholder(s) {lost}')
        status = 'ok  ' if not issues else 'FAIL'
        print(f'{status} {name}: {len(local)}/{len(messages)} messages')
        for issue in issues:
            print('     ' + issue)
        problems += len(issues)
    sys.exit(1 if problems else 0)


if __name__ == '__main__':
    main()
