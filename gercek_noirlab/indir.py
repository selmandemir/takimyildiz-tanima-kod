import csv, json, os, time, urllib.parse, urllib.request
UA = 'ders-projesi-takimyildiz/1.0 (egitim amacli)'
API = 'https://commons.wikimedia.org/w/api.php'
klasor = os.path.dirname(os.path.abspath(__file__))
os.makedirs(os.path.join(klasor, 'img'), exist_ok=True)
for r in csv.DictReader(open(os.path.join(klasor, 'liste.csv'), encoding='utf-8')):
    hedef = os.path.join(klasor, 'img', '%03d.jpg' % int(r['no']))
    if os.path.exists(hedef):
        continue
    baslik = 'File:' + urllib.parse.unquote(r['sayfa'].rsplit('File:', 1)[1])
    q = urllib.parse.urlencode({'action': 'query', 'format': 'json', 'titles': baslik,
                                'prop': 'imageinfo', 'iiprop': 'url', 'iiurlwidth': 1600})
    d = json.load(urllib.request.urlopen(urllib.request.Request(API + '?' + q, headers={'User-Agent': UA}), timeout=60))
    url = list(d['query']['pages'].values())[0]['imageinfo'][0]['thumburl']
    veri = urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': UA}), timeout=120).read()
    open(hedef, 'wb').write(veri)
    print(r['no'], r['ad'])
    time.sleep(1)
