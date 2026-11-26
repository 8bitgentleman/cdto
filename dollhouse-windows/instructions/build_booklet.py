#!/usr/bin/env python3
"""Retro-Lego-style assembly sheet (PDF): one page per window style.
Run render_images.sh and trim_images.py first.
  python3 build_booklet.py              # fixed + casement pages
  python3 build_booklet.py sliding      # add a sliding page too"""
import os, sys
from reportlab.lib.pagesizes import letter, landscape
from reportlab.lib.utils import ImageReader, simpleSplit
from reportlab.lib.colors import HexColor, white

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "Dollhouse_Window_Build_Guide.pdf")
W, H = landscape(letter)          # 792 x 612
M = 28

RED, BLUE, YEL = HexColor("#d62828"), HexColor("#1d6fd1"), HexColor("#f2b705")
GREEN, INK, GREY = HexColor("#2bb24c"), HexColor("#111111"), HexColor("#9a9a9a")
CHIP = {"A": (RED, white), "B": (BLUE, white), "C": (YEL, INK), "D": (YEL, INK)}

from reportlab.pdfgen import canvas
c = canvas.Canvas(OUT, pagesize=(W, H))
c.setTitle("Dollhouse Window Build Guide")


def fit(name, x, y, w, h):
    im = ImageReader(os.path.join(HERE, "img", name + ".png"))
    iw, ih = im.getSize()
    s = min(w / iw, h / ih)
    c.drawImage(im, x + (w - iw * s) / 2, y + (h - ih * s) / 2, iw * s, ih * s, mask="auto")


def chip(letter_, x, y, r=11):
    bg, fg = CHIP[letter_]
    c.setFillColor(bg); c.setStrokeColor(INK); c.setLineWidth(1.5)
    c.circle(x, y, r, fill=1, stroke=1)
    c.setFillColor(fg); c.setFont("Helvetica-Bold", r * 1.25)
    c.drawCentredString(x, y - r * 0.42, letter_)


def glue_chip(x, y):
    c.setFillColor(GREEN); c.roundRect(x, y - 9, 40, 19, 5, fill=1, stroke=0)
    c.setFillColor(white); c.setFont("Helvetica-Bold", 10)
    c.drawCentredString(x + 20, y - 3, "GLUE")


def words(lines, x, y, size, lead, font="Helvetica-Bold", color=INK, width=None, align="left"):
    c.setFillColor(color); c.setFont(font, size)
    for ln in lines:
        for w_ in (simpleSplit(ln, font, size, width) if width else [ln]):
            (c.drawCentredString if align == "center" else c.drawString)(x, y, w_)
            y -= lead
    return y



GX0, GX1 = M, W - M
GY1, GY0 = H - 80, 116           # top and bottom of the 2x4 grid
cw, ch = (GX1 - GX0) / 4, (GY1 - GY0) / 2


def cell(i):
    col, row = i % 4, i // 4
    return GX0 + col * cw, GY1 - (row + 1) * ch      # bottom-left


def step(i, n, image, caption, chips=(), glue=False, tag=None):
    x, y = cell(i)
    c.setFillColor(INK); c.setFont("Helvetica-Bold", 44)
    c.drawString(x + 8, y + ch - 46, str(n) if n else "")
    cx = x + cw - 18
    for let in reversed(chips):
        chip(let, cx, y + ch - 24, 10); cx -= 25
    if glue:
        glue_chip(cx - 34, y + ch - 24)
    fit(image, x + 6, y + 56, cw - 12, ch - 126)
    if tag:
        c.setFillColor(RED); w_ = c.stringWidth(tag, "Helvetica-Bold", 9) + 14
        c.roundRect(x + 8, y + ch - 72, w_, 15, 4, fill=1, stroke=0)
        c.setFillColor(white); c.setFont("Helvetica-Bold", 8.5)
        c.drawString(x + 15, y + ch - 68, tag)
    words(caption, x + cw / 2, y + 44, 9.5, 11, width=cw - 14, align="center")


PAGES = {
    "fixed": dict(
        title="DOLLHOUSE WINDOW  -  FIXED", sub="2 PIECES:   A (outside window)  +  B (inside trim)",
        pieces="parts_fixed", legend=(("A", "OUTSIDE WINDOW"), ("B", "INSIDE TRIM (all B are the same)"))),
    "casement": dict(
        title="DOLLHOUSE WINDOW  -  OPENING (CASEMENT)", sub="2 PIECES:   A (outside window, little windows already on)  +  B (inside trim)",
        pieces="parts_casement", legend=(("A", "OUTSIDE WINDOW (opens)"), ("B", "INSIDE TRIM (all B are the same)"))),
}


def page(style):
    P = PAGES[style]
    c.setFillColor(INK); c.rect(0, H - 62, W, 62, fill=1, stroke=0)
    c.setFillColor(RED); c.rect(0, H - 66, W, 4, fill=1, stroke=0)
    c.setFillColor(white); c.setFont("Helvetica-Bold", 24)
    c.drawString(M, H - 34, P["title"])
    c.setFont("Helvetica-Bold", 11)
    c.drawString(M, H - 53, P["sub"])

    c.setStrokeColor(GREY); c.setLineWidth(1); c.setDash(2, 3)
    for i in (1, 2, 3):
        c.line(GX0 + i * cw, GY0, GX0 + i * cw, GY1)
    c.line(GX0, GY0 + ch, GX1, GY0 + ch)
    c.setDash()

    x, y = cell(0)
    words(["PIECES"], x + 10, y + ch - 26, 16, 18)
    fit(P["pieces"], x + 2, y + 80, cw - 4, ch - 118)
    for k, (let, txt) in enumerate(P["legend"]):
        chip(let, x + 18, y + 58 - k * 22, 8.5)
        words([txt], x + 32, y + 54 - k * 22, 8.5, 10, width=cw - 40)

    cas = style == "casement"
    step(1, 1, "testfit_" + style, ["TEST FIRST, NO GLUE.", "Push A into the hole from OUTSIDE, then pull it out."], ["A"], tag="NO GLUE")
    step(2, 2, "glue_a_" + style, ["Glue dots on the flat back of A,", "a finger-width in from the edge. None on the box."], ["A"], glue=True)
    step(3, 3, "step1_" + style, ["Push A in from OUTSIDE.", "Arrow on the back points UP." + (" Push on the frame, not the little windows." if cas else "")], ["A"])
    step(4, 4, "glue_b_" + style, ["Glue dots on the flat back of B,", "a finger-width in from the edge."], ["B"], glue=True)
    step(5, 5, "step4_" + style, ["Push B in from INSIDE into A's box", "until it lies flat. It grips A."], ["B"])
    step(6, 6, "tape_" + style, ["Tape both sides to the wall.", "Wait one day, then peel the tape."], [])
    x, y = cell(7)
    words(["DONE!"], x + 10, y + ch - 30, 22, 24)
    fit("done_out_" + style, x + 6, y + 56, cw - 12, ch - 126)
    words(["Outside view." + (" The little windows swing out." if cas else "")], x + cw / 2, y + 44, 9.5, 11, width=cw - 14, align="center")

    c.setFillColor(HexColor("#f3f3f3")); c.rect(0, 0, W, 104, fill=1, stroke=0)
    c.setFillColor(INK); c.rect(0, 104, W, 2, fill=1, stroke=0)
    tips = [
        ("i", INK, "ALL PIECES ARE WHITE", "The colours are only in the pictures. A has a box on the back; B is flat with a short rim."),
        ("!", RED, "NEVER FORCE IT", "If A will not go in, stop. Photo the hole with a ruler across it and send it to Matt."),
        ("G", GREEN, "GLUE", "E6000 or Gorilla Clear Grip, in small dots. Wipe extra at once with a dry cotton swab."),
        ("^", INK, "THIS WAY UP", ("Back of A says A ^ TOP. The arrow points to the sky. The little windows open outward."
                                  if cas else "Back of A says A ^ TOP. The arrow points to the sky.")),
    ]
    tw = (W - 2 * M) / 4
    for i, (sym, col, h_, t_) in enumerate(tips):
        tx = M + i * tw
        c.setFillColor(col); c.circle(tx + 11, 78, 11, fill=1, stroke=0)
        c.setFillColor(white); c.setFont("Helvetica-Bold", 13); c.drawCentredString(tx + 11, 73.5, sym)
        words([h_], tx + 28, 82, 10, 12, color=RED if sym == "!" else INK, width=tw - 40)
        words([t_], tx + 28, 68, 8.8, 10.5, "Helvetica", INK, tw - 40)
    c.showPage()


def sliding_page():
    c.setFillColor(INK); c.rect(0, H - 62, W, 62, fill=1, stroke=0)
    c.setFillColor(white); c.setFont("Helvetica-Bold", 24); c.drawString(M, H - 34, "DOLLHOUSE WINDOW  -  SLIDING")
    c.setFont("Helvetica-Bold", 11); c.drawString(M, H - 53, "Same as FIXED, plus: after step 3, slide C in from INSIDE (no glue). Use the sliding B.")
    fit("parts_sliding", M, H / 2 - 40, W / 2 - 2 * M, H / 2 - 40)
    fit("step2_sliding", W / 2, H / 2 - 40, W / 2 - M, H / 2 - 40)
    c.showPage()


for st in ("fixed", "casement"):
    page(st)
if "sliding" in sys.argv[1:]:
    sliding_page()
c.save()
print("wrote", OUT)
