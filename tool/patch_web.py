"""Đặt tên, mô tả, ngôn ngữ cho file index.html và manifest.json do `flutter create` sinh ra."""
import json
import pathlib
import re

name = "Thôi Thuốc"
desc = "Người đồng hành cai thuốc lá miễn phí, không quảng cáo. Bản dùng thử trên web."

index = pathlib.Path("web/index.html")
html = index.read_text(encoding="utf-8")
html = html.replace('<html>', '<html lang="vi">', 1)
html = re.sub(r"<title>.*?</title>", f"<title>{name} – Cai thuốc lá</title>", html, flags=re.S)
html = re.sub(r'<meta name="description" content="[^"]*">', f'<meta name="description" content="{desc}">', html)
html = re.sub(r'<meta name="apple-mobile-web-app-title" content="[^"]*">',
              f'<meta name="apple-mobile-web-app-title" content="{name}">', html)
index.write_text(html, encoding="utf-8")

mpath = pathlib.Path("web/manifest.json")
manifest = json.loads(mpath.read_text(encoding="utf-8"))
manifest.update({"name": name, "short_name": name, "description": desc, "lang": "vi"})
mpath.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
print("Đã cập nhật web/index.html và web/manifest.json")
