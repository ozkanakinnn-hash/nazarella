#!/usr/bin/env python3
"""Geçici iOS derleme kopyasını reklama göre hazırlar: ios_reklam.py gercek|deneme|kapali (depoda çalıştırma).
gercek: data/ads.json kimlikleri | deneme: Google örnek reklamı, hata ayıklama paketi, asla yüklenmez | kapali: reklam yok"""
import json, re, subprocess, sys

mode = sys.argv[1]
assert mode in ("gercek", "deneme", "kapali"), mode
DEMO = "ca-app-pub-3940256099942544"
ads = json.load(open("data/ads.json"))
app, unit = ads["ios"]["app_id"], ads["ios"]["rewarded"]
if mode == "kapali":
    ads["ios"] = {"app_id": "", "rewarded": ""}
    json.dump(ads, open("data/ads.json", "w"))
else:
    if mode == "deneme":
        app = DEMO + "~1458002511"
    elif not re.fullmatch(r"ca-app-pub-\d{16}~\d{8,12}", app) or not re.fullmatch(r"ca-app-pub-\d{16}/\d{8,12}", unit) or DEMO in app + unit:
        sys.exit("::error::data/ads.json: iOS reklam kimlikleri eksik ya da hatalı (app_id '~', rewarded '/' içerir)")
    elif app.split("~")[0] != unit.split("/")[0]:
        sys.exit("::error::Uygulama ve reklam birimi farklı yayıncıya ait")
    subprocess.run([sys.executable, "tools/install_admob.py", "--native", "--platform", "ios", "--enable"], check=True)
    cfg = open("project.godot", encoding="utf-8").read()
    assert "[admob]" not in cfg
    open("project.godot", "w", encoding="utf-8").write(cfg + f'\n[admob]\n\ngeneral/ios/enabled=true\ngeneral/ios/app_id="{app}"\n')
print("DURUM reklam:", mode)
