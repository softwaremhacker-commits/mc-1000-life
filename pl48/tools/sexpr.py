"""Minimal KiCad S-expression parse/serialize. Strings = ('STR', value)."""
def parse(s):
    toks = []; i = 0; n = len(s)
    while i < n:
        c = s[i]
        if c.isspace():
            i += 1
        elif c in '()':
            toks.append(c); i += 1
        elif c == '"':
            j = i + 1; buf = ''
            while s[j] != '"':
                if s[j] == '\\':
                    buf += s[j + 1]; j += 2
                else:
                    buf += s[j]; j += 1
            toks.append(('STR', buf)); i = j + 1
        else:
            j = i
            while j < n and not s[j].isspace() and s[j] not in '()':
                j += 1
            toks.append(s[i:j]); i = j
    pos = [0]
    def rec():
        t = toks[pos[0]]; pos[0] += 1
        if t == '(':
            out = []
            while toks[pos[0]] != ')':
                out.append(rec())
            pos[0] += 1
            return out
        return t
    return rec()

def is_str(x):
    return isinstance(x, tuple) and x[0] == 'STR'

def dump(node, indent=0):
    if is_str(node):
        return '"' + node[1].replace('\\', '\\\\').replace('"', '\\"') + '"'
    if not isinstance(node, list):
        return str(node)
    if not node:
        return '()'
    # keep short lists on one line
    flat = ' '.join(dump(c) for c in node)
    if len(flat) < 110 and not any(isinstance(c, list) and len(c) > 4 for c in node):
        return '(' + flat + ')'
    pad = '  ' * (indent + 1)
    parts = [dump(node[0])]
    for c in node[1:]:
        parts.append('\n' + pad + dump(c, indent + 1))
    return '(' + ''.join(parts) + '\n' + '  ' * indent + ')'

def find_all(node, head):
    out = []
    if isinstance(node, list):
        if node and node[0] == head:
            out.append(node)
        for c in node:
            out += find_all(c, head)
    return out

def child(node, head):
    for c in node[1:]:
        if isinstance(c, list) and c and c[0] == head:
            return c
    return None
