import io, os, re, sys, urllib.request

offset = int(sys.argv[1])
chunk = int(sys.argv[2])
bad = re.compile(r'[&+%#= ]')

if not os.path.exists('rockyou.txt'):
    print('تنزيل القائمة...')
    urllib.request.urlretrieve(
        'https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt',
        'rockyou.txt')

tried = set()
for f in ('tried.txt', 'done.txt'):
    if os.path.exists(f):
        tried |= {l.strip() for l in io.open(f, encoding='utf-8', errors='ignore')}

seen = set()
out = []
with io.open('rockyou.txt', encoding='utf-8', errors='ignore') as f:
    for line in f:
        x = line.rstrip('\r\n')
        if not (6 <= len(x) <= 30) or bad.search(x) or x in tried or x in seen:
            continue
        seen.add(x)
        if len(seen) > offset and len(out) < chunk:
            out.append(x)

io.open('total.txt', 'w').write(str(len(seen)))
io.open('words.txt', 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
print('إجمالي القائمة:', len(seen), '| حجم الدفعة:', len(out), '| من:', offset)
