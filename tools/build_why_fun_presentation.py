from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_AUTO_SHAPE_TYPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Path_of_the_Forsaken_Why_It_Is_Fun.pptx"

BG = RGBColor(15, 23, 42)
TITLE = RGBColor(56, 189, 248)
TEXT = RGBColor(203, 213, 225)
MUTED = RGBColor(148, 163, 184)
WHITE = RGBColor(241, 245, 249)


def img(path: str) -> str:
    return str((ROOT / path).resolve())


def add_bg(slide) -> None:
    bg = slide.shapes.add_shape(MSO_AUTO_SHAPE_TYPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg.fill.solid()
    bg.fill.fore_color.rgb = BG
    bg.line.fill.background()


def add_header(slide, tag: str, title: str) -> None:
    t = slide.shapes.add_textbox(Inches(0.67), Inches(0.28), Inches(4.0), Inches(0.3))
    p = t.text_frame.paragraphs[0]
    p.text = tag
    p.font.name = "Inter"
    p.font.size = Pt(10)
    p.font.bold = True
    p.font.color.rgb = TITLE

    h = slide.shapes.add_textbox(Inches(0.67), Inches(0.67), Inches(11.9), Inches(0.9))
    hp = h.text_frame.paragraphs[0]
    hp.text = title
    hp.font.name = "Cinzel"
    hp.font.size = Pt(32)
    hp.font.bold = True
    hp.font.color.rgb = TITLE


def add_card(slide, title: str, body: str, x: float, y: float, w: float, h: float, icon: str = "") -> None:
    card = slide.shapes.add_shape(MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    card.fill.solid()
    card.fill.fore_color.rgb = RGBColor(30, 41, 59)
    card.line.color.rgb = RGBColor(51, 65, 85)

    if icon:
        i = slide.shapes.add_textbox(Inches(x + 0.18), Inches(y + 0.08), Inches(0.45), Inches(0.35))
        ip = i.text_frame.paragraphs[0]
        ip.text = icon
        ip.font.name = "Inter"
        ip.font.size = Pt(18)
        ip.font.color.rgb = WHITE

    t = slide.shapes.add_textbox(Inches(x + 0.65), Inches(y + 0.11), Inches(w - 0.75), Inches(0.3))
    tp = t.text_frame.paragraphs[0]
    tp.text = title
    tp.font.name = "Inter"
    tp.font.size = Pt(12)
    tp.font.bold = True
    tp.font.color.rgb = TITLE

    b = slide.shapes.add_textbox(Inches(x + 0.65), Inches(y + 0.44), Inches(w - 0.8), Inches(h - 0.55))
    bp = b.text_frame.paragraphs[0]
    bp.text = body
    bp.font.name = "Inter"
    bp.font.size = Pt(10)
    bp.font.color.rgb = MUTED


def add_image_or_placeholder(slide, image_path: str | None, x: float, y: float, w: float, h: float, caption: str = "") -> None:
    if image_path and Path(image_path).exists():
        slide.shapes.add_picture(image_path, Inches(x), Inches(y), width=Inches(w), height=Inches(h))
    else:
        ph = slide.shapes.add_shape(MSO_AUTO_SHAPE_TYPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
        ph.fill.solid()
        ph.fill.fore_color.rgb = RGBColor(30, 41, 59)
        ph.line.color.rgb = RGBColor(100, 116, 139)
        p = ph.text_frame.paragraphs[0]
        p.text = "Insert screenshot here"
        p.font.name = "Inter"
        p.font.size = Pt(14)
        p.font.color.rgb = WHITE
        p.alignment = PP_ALIGN.CENTER
    if caption:
        c = slide.shapes.add_textbox(Inches(x), Inches(y + h + 0.05), Inches(w), Inches(0.25))
        cp = c.text_frame.paragraphs[0]
        cp.text = caption
        cp.font.name = "Inter"
        cp.font.size = Pt(9)
        cp.font.color.rgb = MUTED
        cp.alignment = PP_ALIGN.CENTER


def add_bullets(slide, lines: list[str], x: float, y: float, w: float, h: float) -> None:
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.clear()
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = line
        p.font.name = "Inter"
        p.font.size = Pt(15)
        p.font.color.rgb = TEXT


def main() -> None:
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)

    # Slide 1: Title
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    t = s.shapes.add_textbox(Inches(0.67), Inches(1.5), Inches(11.9), Inches(1.2))
    tp = t.text_frame.paragraphs[0]
    tp.text = "Path of the Forsaken"
    tp.font.name = "Cinzel"
    tp.font.size = Pt(54)
    tp.font.bold = True
    tp.font.color.rgb = TITLE
    tp.alignment = PP_ALIGN.CENTER
    sub = s.shapes.add_textbox(Inches(0.67), Inches(2.85), Inches(11.9), Inches(0.5))
    sp = sub.text_frame.paragraphs[0]
    sp.text = "Why It Is Fun"
    sp.font.name = "Inter"
    sp.font.size = Pt(24)
    sp.font.bold = True
    sp.font.color.rgb = TEXT
    sp.alignment = PP_ALIGN.CENTER
    add_image_or_placeholder(s, img("resources/assets/background/Path_Of_The_Forsaken.png"), 2.1, 3.45, 9.1, 3.1)

    # Slide 2: Core thesis
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    add_header(s, "Core Thesis", "Why Players Keep Coming Back")
    add_bullets(
        s,
        [
            "• Every run feels different.",
            "• Every choice has consequences.",
            "• Every build changes how you solve fights and events.",
            "• The game gives tension, payoff, and discovery in a tight loop.",
        ],
        0.8,
        1.9,
        6.3,
        4.7,
    )
    add_image_or_placeholder(s, img("resources/assets/routeimage/the_forsaken_message.png"), 7.2, 1.95, 5.0, 4.1, "Choices that echo later")

    # Slide 3: Run variety
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    add_header(s, "Variety", "No Two Runs Are The Same")
    add_card(s, "Different Route Offers", "Route cards change each run, so your path and risk profile shift constantly.", 0.8, 1.9, 5.7, 1.2, "🗺️")
    add_card(s, "Different Event Chains", "Flags/counters unlock different outcomes, so repeated events can play differently.", 0.8, 3.25, 5.7, 1.2, "🎭")
    add_card(s, "Different Combat Context", "Enemy combinations, act pacing, and hazards keep encounters fresh.", 0.8, 4.6, 5.7, 1.2, "⚔️")
    add_image_or_placeholder(s, None, 7.0, 1.95, 5.3, 4.15, "Insert route screen showing 3 different event cards")

    # Slide 4: Build expression
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    add_header(s, "Build Expression", "Players Can Play Their Own Way")
    add_card(s, "Stats + Gear", "STR/CON choices and equipment bonuses create distinct strengths.", 0.8, 1.9, 5.7, 1.2, "🧩")
    add_card(s, "Boons + Modifiers", "Run modifiers and boon effects push new strategies each attempt.", 0.8, 3.25, 5.7, 1.2, "✨")
    add_card(s, "Risk/Reward Choices", "You can play safe for consistency or gamble for stronger spikes.", 0.8, 4.6, 5.7, 1.2, "🎲")
    add_image_or_placeholder(s, img("resources/assets/background/perk_shop.png"), 7.0, 1.95, 5.3, 4.15, "Perk/meta progression supports replayability")

    # Slide 5: Event fun
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    add_header(s, "Event Design", "Many Unique Events, Simple But Impactful")
    add_bullets(
        s,
        [
            "• Events are readable, quick, and varied in tone.",
            "• Players choose between resources, safety, and long-term effects.",
            "• Story flags make choices matter later in the run.",
            "• High event count increases curiosity and discovery.",
        ],
        0.8,
        1.9,
        6.2,
        4.6,
    )
    add_image_or_placeholder(s, img("resources/assets/routeimage/the_accord_reckoning.png"), 7.1, 1.95, 5.1, 4.15, "Narrative payoff event")

    # Slide 6: Game feel
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    add_header(s, "Game Feel", "Satisfying Moment-To-Moment Loop")
    add_card(s, "Combat Clarity", "Intent indicators and feedback make decisions feel meaningful.", 0.8, 1.9, 5.7, 1.2, "🎯")
    add_card(s, "Pacing Rhythm", "Fight -> camp -> route creates tension and relief.", 0.8, 3.25, 5.7, 1.2, "🏕️")
    add_card(s, "Audio & Atmosphere", "Scene music and boss phase shifts increase emotional impact.", 0.8, 4.6, 5.7, 1.2, "🎧")
    add_image_or_placeholder(s, img("resources/assets/routeimage/dragon.png"), 7.0, 1.95, 5.3, 4.15, "Climactic final boss moment")

    # Slide 7: one-sentence close
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_bg(s)
    add_header(s, "Closing Line", "One-Sentence Summary")
    quote = s.shapes.add_textbox(Inches(1.0), Inches(2.25), Inches(11.3), Inches(2.2))
    qp = quote.text_frame.paragraphs[0]
    qp.text = "\"The game is fun because every run asks new questions: what risk do you take, what build do you commit to, and how your choices come back later.\""
    qp.font.name = "Inter"
    qp.font.size = Pt(26)
    qp.font.bold = True
    qp.font.color.rgb = WHITE
    qp.alignment = PP_ALIGN.CENTER

    prs.save(str(OUT))
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
