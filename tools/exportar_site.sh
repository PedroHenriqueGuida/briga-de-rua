#!/usr/bin/env bash
# Exporta o Briga de Rua para o site proprio (GitHub Pages) em ../site_briga/
# Uso: tools/exportar_site.sh [caminho/do/godot]
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${1:-/opt/godot/Godot_v4.7-stable_linux.x86_64}"
rm -rf ../site_briga && mkdir -p ../site_briga
"$GODOT" --headless --path . --export-release "Web Site" ../site_briga/index.html
python3 - <<'PY'
import json, re
d = "../site_briga/"
p = d + "index.service.worker.js"
s = open(p).read()
# igual ao Jardim: o novo service worker assume na hora; o jogo (html, js, pck) vem da rede
# primeiro (o cache so vale sem internet); o motor (index.wasm, nao muda) vem do cache.
a = "cache.addAll(CACHED_FILES)"
b = "cache.addAll(CACHED_FILES.map((f) => new Request(f, { cache: 'reload' })))"
f = "let cached = await cache.match(event.request);"
g = """if (!url.endsWith('.wasm')) {
					try {
						return await fetchAndCache(event, cache, isCacheable);
					} catch (e) {
						const old = await cache.match(event.request);
						if (old != null) return old;
						if (isNavigate) return caches.match(OFFLINE_URL);
						throw e;
					}
				}
				let cached = await cache.match(event.request);"""
i1 = "self.addEventListener('install', (event) => {"
i2 = "self.addEventListener('install', (event) => {\n\tself.skipWaiting();"
k1 = "self.addEventListener('activate', (event) => {"
k2 = "self.addEventListener('activate', (event) => {\n\tevent.waitUntil(self.clients.claim());"
for x in (a, f, i1, k1):
    assert x in s, "service worker do Godot mudou: revisar tools/exportar_site.sh (" + x[:30] + ")"
s = s.replace(a, b).replace(f, g, 1).replace(i1, i2, 1).replace(k1, k2, 1)
s = re.sub(r"const CACHE_PREFIX = '[^']*';", "const CACHE_PREFIX = 'BrigaDeRua-sw-cache-';", s)
open(p, "w").write(s)
m = d + "index.manifest.json"
j = json.load(open(m))
j["name"] = j["short_name"] = "Briga de Rua"
json.dump(j, open(m, "w"), ensure_ascii=False)
PY
python3 /home/claude/patch_html.py ../site_briga/index.html --site
touch ../site_briga/.nojekyll
ls -la ../site_briga
