"""Draw the translated headline on the store hero image, one file per language.

Usage:
  python3 make_hero_images.py BASE_IMAGE FONT_DIR OUT_DIR

BASE_IMAGE is the 1440 x 720 hero picture without text
(images/hero/hero-1440x720-no-text.jpg, or its lossless original).
The English hero was drawn by the image generator and is not rebuilt here.

FONT_DIR must hold these files (all from Google Fonts, SIL Open Font License):
  barlow-800i.ttf      Barlow Condensed ExtraBold Italic (Latin, Vietnamese)
  robotocond-800i.ttf  Roboto Condensed ExtraBold Italic (Cyrillic, Greek)
  kanit-700i.ttf       Kanit Bold Italic (Thai)
  notojp-900.ttf, notokr-900.ttf, notosc-900.ttf, nototc-900.ttf
                       Noto Sans JP / KR / SC / TC Black
  cairo-800.ttf        Cairo ExtraBold (Arabic)
  heebo-800.ttf        Heebo ExtraBold (Hebrew)
  montserrat-600.ttf   Montserrat SemiBold (subtitle)

Needs Pillow built with Raqm (Arabic and Hebrew shaping) and fontTools.
Each headline is three lines; the third one is orange. A line that does not
fit is drawn smaller, down to 30 px: shorten the wording rather than go lower.
"""
import os
import sys

from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFilter, ImageFont

WHITE = (250, 249, 245)
ORANGE = (254, 178, 49)
SHADOW = (0, 0, 0, 170)
X_LEFT, X_RIGHT, TOP = 1080, 1408, 352
LINE_STEP = 54
MAX_BYTES = 150_000
SUBTITLE = "Urban Football  \u00b7  Connect IQ"
LATIN = "barlow-800i.ttf"
CYR = "robotocond-800i.ttf"

HEADLINES = {
 'fre':(LATIN,['SCORE, CHRONOS','& ARBITRAGE','POUR LE FOOT À 5']),
 'deu':(LATIN,['SPIELSTAND, TIMER','& SCHIRI-TOOLS','FÜRS KLEINFELD']),
 'spa':(LATIN,['MARCADOR, CRONOS','Y ARBITRAJE','PARA FÚTBOL 5']),
 'ita':(LATIN,['PUNTEGGIO, TIMER','E ARBITRAGGIO','PER IL CALCIO A 5']),
 'por':(LATIN,['PLACAR, CRONÔMETROS','E ARBITRAGEM','PARA FUTEBOL DE 5']),
 'por-pt':(LATIN,['RESULTADO, CRONÓMETRO','E ARBITRAGEM','PARA FUTEBOL DE 5']),
 'dut':(LATIN,['SCORE, TIMERS','& ARBITRAGE','VOOR 5 TEGEN 5']),
 'dan':(LATIN,['STILLING, TIMERE','& DOMMERVÆRKTØJER','TIL 5-MANDS FODBOLD']),
 'swe':(LATIN,['RESULTAT, TIMERS','& DOMARVERKTYG','FÖR 5-MANNAFOTBOLL']),
 'nob':(LATIN,['STILLING, TIMERE','& DOMMERVERKTØY','FOR 5 MOT 5']),
 'fin':(LATIN,['TULOS, AJASTIMET','& TUOMARIN TYÖKALUT','5 VS 5 -PELEIHIN']),
 'est':(LATIN,['SKOOR, TAIMERID','JA KOHTUNIKUTÖÖ','5 VS 5 MÄNGUDEKS']),
 'lav':(LATIN,['REZULTĀTS, TAIMERI','UN TIESNEŠA RĪKI','SPĒLĒM 5 PRET 5']),
 'lit':(LATIN,['REZULTATAS, LAIKAS','IR TEISĖJO ĮRANKIAI','ŽAIDIMUI 5 PRIEŠ 5']),
 'pol':(LATIN,['WYNIK, STOPERY','I NARZĘDZIA SĘDZIEGO','DO GRY 5 NA 5']),
 'ces':(LATIN,['SKÓRE A ČASOVAČE','NÁSTROJE ROZHODČÍHO','PRO MALOU KOPANOU']),
 'slo':(LATIN,['SKÓRE A ČASOVAČE','NÁSTROJE ROZHODCU','PRE MALÝ FUTBAL']),
 'slv':(LATIN,['REZULTAT, ČASOVNIKI','IN SODNIŠKA ORODJA','ZA MALI NOGOMET']),
 'hrv':(LATIN,['REZULTAT, MJERAČI','I SUDAČKI ALATI','ZA MALI NOGOMET']),
 'hun':(LATIN,['EREDMÉNY, IDŐZÍTŐK','ÉS BÍRÓI ESZKÖZÖK','KISPÁLYÁS FOCIHOZ']),
 'ron':(LATIN,['SCOR, CRONOMETRE','ȘI ARBITRAJ','PENTRU MINIFOTBAL']),
 'tur':(LATIN,['SKOR, SÜRE','VE HAKEM ARAÇLARI','HALI SAHA İÇİN']),
 'ind':(LATIN,['SKOR, TIMER','& ALAT WASIT','UNTUK 5 LAWAN 5']),
 'zsm':(LATIN,['SKOR, PEMASA','& ALAT PENGADIL','UNTUK 5 SEBELAH']),
 'vie':(LATIN,['TỶ SỐ, ĐỒNG HỒ','& CÔNG CỤ TRỌNG TÀI','CHO BÓNG ĐÁ 5 NGƯỜI']),
 'bul':(CYR,['РЕЗУЛТАТ, ТАЙМЕРИ','И СЪДИЙСТВО','ЗА 5 СРЕЩУ 5']),
 'rus':(CYR,['СЧЁТ, ТАЙМЕРЫ','И СУДЕЙСТВО','ДЛЯ ИГР 5 НА 5']),
 'ukr':(CYR,['РАХУНОК, ТАЙМЕРИ','ТА СУДДІВСТВО','ДЛЯ ІГОР 5 НА 5']),
 'gre':(CYR,['ΣΚΟΡ, ΧΡΟΝΟΜΕΤΡΑ','& ΔΙΑΙΤΗΣΙΑ','ΓΙΑ ΤΟ 5X5']),
 'tha':('kanit-700i.ttf',['สกอร์ ตัวจับเวลา','และเครื่องมือผู้ตัดสิน','สำหรับฟุตบอล 5 คน']),
 'jpn':('notojp-900.ttf',['スコア、タイマー','＆審判ツール','5人制サッカーに']),
 'kor':('notokr-900.ttf',['점수, 타이머','& 심판 도구','5인제 축구용']),
 'zhs':('notosc-900.ttf',['比分、计时器','与裁判工具','专为五人制足球']),
 'zht':('nototc-900.ttf',['比分、計時器','與裁判工具','專為五人制足球']),
 'ara':('cairo-800.ttf',['النتيجة، المؤقتات','وأدوات التحكيم','لكرة القدم الخماسية']),
 'heb':('heebo-800.ttf',['תוצאה, טיימרים','וכלי שיפוט','למשחקי 5 נגד 5']),
}

RTL = {"ara", "heb"}
LANGUAGE_TAGS = {"ara": "ar", "heb": "he", "tha": "th", "jpn": "ja", "kor": "ko",
                 "zhs": "zh-Hans", "zht": "zh-Hant"}
START_SIZES = {LATIN: 49, CYR: 47, "kanit-700i.ttf": 45, "notojp-900.ttf": 41,
               "notokr-900.ttf": 42, "notosc-900.ttf": 43, "nototc-900.ttf": 43,
               "cairo-800.ttf": 40, "heebo-800.ttf": 45}


def missing_glyphs(font_path, text, cache={}):
    if font_path not in cache:
        cache[font_path] = TTFont(font_path).getBestCmap()
    return [c for c in text if not c.isspace() and ord(c) not in cache[font_path]]


def draw_hero(base, font_dir, code, font_file, lines):
    font_path = os.path.join(font_dir, font_file)
    missing = [c for line in lines for c in missing_glyphs(font_path, line)]
    if missing:
        raise SystemExit("%s: %s has no glyph for %r" % (code, font_file, missing))
    options = {}
    if code in RTL:
        options["direction"] = "rtl"
    if code in LANGUAGE_TAGS:
        options["language"] = LANGUAGE_TAGS[code]
    size = START_SIZES[font_file]
    while True:
        font = ImageFont.truetype(font_path, size, layout_engine=ImageFont.Layout.RAQM)
        widest = max(font.getlength(line, **options) for line in lines)
        if widest <= X_RIGHT - X_LEFT or size <= 30:
            break
        size -= 1
    subtitle_font = ImageFont.truetype(os.path.join(font_dir, "montserrat-600.ttf"), 19)

    image = base.copy().convert("RGBA")
    shadow = Image.new("RGBA", image.size, (0, 0, 0, 0))
    text = Image.new("RGBA", image.size, (0, 0, 0, 0))
    shadow_draw, text_draw = ImageDraw.Draw(shadow), ImageDraw.Draw(text)
    rtl = code in RTL
    anchor = "rs" if rtl else "ls"
    y = TOP + 38
    for index, line in enumerate(lines):
        x = X_RIGHT if rtl else X_LEFT
        shadow_draw.text((x + 2, y + 3), line, font=font, fill=SHADOW, anchor=anchor, **options)
        text_draw.text((x, y), line, font=font, fill=ORANGE if index == 2 else WHITE,
                       anchor=anchor, **options)
        y += LINE_STEP
    y = y - LINE_STEP + 38
    x = X_RIGHT if rtl else X_LEFT + 3
    shadow_draw.text((x + 1, y + 2), SUBTITLE, font=subtitle_font, fill=SHADOW, anchor=anchor)
    text_draw.text((x, y), SUBTITLE, font=subtitle_font, fill=WHITE, anchor=anchor)
    shadow = shadow.filter(ImageFilter.GaussianBlur(4))
    image = Image.alpha_composite(Image.alpha_composite(image, shadow), text)
    return image.convert("RGB"), size


def main(base_path, font_dir, out_dir):
    base = Image.open(base_path).convert("RGB")
    if base.size != (1440, 720):
        raise SystemExit("the base image must be 1440 x 720")
    os.makedirs(out_dir, exist_ok=True)
    for code, (font_file, lines) in HEADLINES.items():
        image, size = draw_hero(base, font_dir, code, font_file, lines)
        out_path = os.path.join(out_dir, "hero-1440x720-%s.jpg" % code)
        for quality in (84, 80, 76, 72, 68):
            image.save(out_path, quality=quality, optimize=True, progressive=True)
            if os.path.getsize(out_path) < MAX_BYTES:
                break
        print(code, "font size", size, "-", os.path.getsize(out_path) // 1024, "KB")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2], sys.argv[3])
