import csv
import json

with open("veri/hygdata_v41.csv", encoding="utf-8") as f, \
     open("veri/yildizlar.csv", "w", newline="", encoding="utf-8") as g:
    w = csv.writer(g)
    w.writerow(["hip", "ra", "dec", "mag", "con"])
    n = 0
    for r in csv.DictReader(f):
        if r["proper"] == "Sol" or not r["mag"]:
            continue
        mag = float(r["mag"])
        if mag > 8.0:
            continue
        hip = int(r["hip"]) if r["hip"] else 0
        w.writerow([hip, "%.6f" % (float(r["ra"]) * 15.0), "%.6f" % float(r["dec"]),
                    "%.2f" % mag, r["con"] or "-"])
        n += 1
print("yildiz", n)

d = json.load(open("veri/stellarium_modern_index.json", encoding="utf-8"))
with open("veri/cizgiler.csv", "w", newline="") as g, \
     open("veri/takimyildizlar.csv", "w", newline="", encoding="utf-8") as h:
    w = csv.writer(g)
    w.writerow(["con", "hip1", "hip2"])
    v = csv.writer(h)
    v.writerow(["con", "latince", "ingilizce"])
    m = 0
    for c in d["constellations"]:
        kisa = c["id"].split()[-1]
        v.writerow([kisa, c["common_name"].get("native", ""), c["common_name"].get("english", "")])
        for cizgi in c["lines"]:
            for a, b in zip(cizgi[:-1], cizgi[1:]):
                if isinstance(a, int) and isinstance(b, int):
                    w.writerow([kisa, a, b])
                    m += 1
print("takimyildiz", len(d["constellations"]), "cizgi", m)
