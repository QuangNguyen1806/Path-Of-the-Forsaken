from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_AUTO_SHAPE_TYPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Path_of_the_Forsaken_Final_Presentation_May13.pptx"

# Palette matched from prior decks
BG = RGBColor(15, 23, 42)  # 0F172A
TITLE = RGBColor(56, 189, 248)  # 38BDF8
TEXT = RGBColor(203, 213, 225)  # CBD5E1
MUTED = RGBColor(148, 163, 184)  # 94A3B8
WHITE = RGBColor(241, 245, 249)  # F1F5F9


def img(path: str) -> str:
    return str((ROOT / path).resolve())


def add_dark_bg(slide) -> None:
    bg = slide.shapes.add_shape(MSO_AUTO_SHAPE_TYPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
    bg.fill.solid()
    bg.fill.fore_color.rgb = BG
    bg.line.fill.background()


def add_top_tag(slide, text: str, color: RGBColor = TITLE) -> None:
    box = slide.shapes.add_textbox(Inches(0.67), Inches(0.28), Inches(2.8), Inches(0.28))
    tf = box.text_frame
    tf.clear()
    p = tf.paragraphs[0]
    p.text = text
    p.font.name = "Inter"
    p.font.size = Pt(9)
    p.font.bold = True
    p.font.color.rgb = color


def add_big_heading(slide, text: str) -> None:
    box = slide.shapes.add_textbox(Inches(0.67), Inches(0.68), Inches(11.6), Inches(0.9))
    tf = box.text_frame
    tf.clear()
    p = tf.paragraphs[0]
    p.text = text
    p.font.name = "Cinzel"
    p.font.size = Pt(30)
    p.font.bold = True
    p.font.color.rgb = TITLE


def add_bullets(slide, lines: list[str], x: float, y: float, w: float, h: float, size: int = 14) -> None:
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.word_wrap = True
    tf.clear()
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = line
        p.level = 0
        p.font.name = "Inter"
        p.font.size = Pt(size)
        p.font.color.rgb = TEXT


def add_card(slide, title: str, body: str, x: float, y: float, w: float, h: float, icon: str = "") -> None:
    card = slide.shapes.add_shape(MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    card.fill.solid()
    card.fill.fore_color.rgb = RGBColor(30, 41, 59)  # slate-800
    card.line.color.rgb = RGBColor(51, 65, 85)  # slate-700

    if icon:
        ib = slide.shapes.add_textbox(Inches(x + 0.15), Inches(y + 0.08), Inches(0.5), Inches(0.4))
        itf = ib.text_frame
        ip = itf.paragraphs[0]
        ip.text = icon
        ip.font.name = "Inter"
        ip.font.size = Pt(18)
        ip.font.color.rgb = WHITE

    t = slide.shapes.add_textbox(Inches(x + 0.7), Inches(y + 0.12), Inches(w - 0.8), Inches(0.3))
    ttf = t.text_frame
    tp = ttf.paragraphs[0]
    tp.text = title
    tp.font.name = "Inter"
    tp.font.size = Pt(12)
    tp.font.bold = True
    tp.font.color.rgb = TITLE

    b = slide.shapes.add_textbox(Inches(x + 0.7), Inches(y + 0.45), Inches(w - 0.8), Inches(h - 0.55))
    btf = b.text_frame
    bp = btf.paragraphs[0]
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
        tf = ph.text_frame
        tf.clear()
        p = tf.paragraphs[0]
        p.text = "Insert gameplay screenshot"
        p.font.name = "Inter"
        p.font.size = Pt(16)
        p.font.color.rgb = WHITE
        p.alignment = PP_ALIGN.CENTER
    if caption:
        c = slide.shapes.add_textbox(Inches(x), Inches(y + h + 0.05), Inches(w), Inches(0.25))
        cf = c.text_frame
        cp = cf.paragraphs[0]
        cp.text = caption
        cp.font.name = "Inter"
        cp.font.size = Pt(9)
        cp.font.color.rgb = MUTED
        cp.alignment = PP_ALIGN.CENTER


def slide_cover(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    icon = s.shapes.add_textbox(Inches(0.67), Inches(0.35), Inches(11.9), Inches(1.0))
    ip = icon.text_frame.paragraphs[0]
    ip.text = "⚔️"
    ip.font.name = "Inter"
    ip.font.size = Pt(72)
    ip.font.color.rgb = WHITE
    ip.alignment = PP_ALIGN.CENTER

    title = s.shapes.add_textbox(Inches(0.67), Inches(2.05), Inches(11.9), Inches(1.3))
    tp = title.text_frame.paragraphs[0]
    tp.text = "Path of the Forsaken"
    tp.font.name = "Cinzel"
    tp.font.size = Pt(54)
    tp.font.bold = True
    tp.font.color.rgb = TITLE
    tp.alignment = PP_ALIGN.CENTER

    sub = s.shapes.add_textbox(Inches(0.67), Inches(3.55), Inches(11.9), Inches(0.4))
    sp = sub.text_frame.paragraphs[0]
    sp.text = "Final Presentation · May 13 · Quang Nguyen"
    sp.font.name = "Inter"
    sp.font.size = Pt(14)
    sp.font.color.rgb = MUTED
    sp.alignment = PP_ALIGN.CENTER

    add_image_or_placeholder(s, img("resources/assets/background/Path_Of_The_Forsaken.png"), 2.15, 4.1, 9.0, 2.9)


def slide_concept(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Game Refresher")
    add_big_heading(s, "Concept & Inspiration")
    add_card(
        s,
        "Game Concept",
        "A dark fantasy turn-based roguelike RPG where an exiled fighter moves through a hostile road, making combat and story choices that shape each run.",
        0.8,
        1.9,
        5.8,
        1.8,
        "🎮",
    )
    add_card(
        s,
        "Main Inspirations",
        "Undertale and Darkest Dungeon for mood + tactical pacing, then expanded with route events, meta progression, and consequence flags.",
        0.8,
        3.9,
        5.8,
        1.8,
        "🧠",
    )
    add_image_or_placeholder(s, img("resources/assets/routeimage/the_name-eater_prelude.png"), 7.0, 2.0, 5.5, 4.1, "Narrative spine: Name-Eater arc")


def slide_core_loop(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Core Systems")
    add_big_heading(s, "Core Mechanics & Gameplay")
    add_card(s, "Route", "Choose between combat, event, shop, and camp paths every step.", 0.8, 1.8, 5.7, 1.1, "🗺️")
    add_card(s, "Combat", "Turn-based fights with class stats, enemy intent, equipment, and modifiers.", 0.8, 3.05, 5.7, 1.1, "⚔️")
    add_card(s, "Camp & Build", "Heal, recover, and plan your build between encounters.", 0.8, 4.3, 5.7, 1.1, "🏕️")
    add_card(s, "Run Structure", "3 acts, 15 total encounters (5 per act), then boss progression.", 0.8, 5.55, 5.7, 1.1, "📈")
    add_image_or_placeholder(s, None, 7.0, 1.9, 5.5, 4.2, "Insert: route screen + one combat screenshot")


def slide_new_since_week2(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "What Changed")
    add_big_heading(s, "Execution Progress Since Week 2")
    add_bullets(
        s,
        [
            "• Expanded from early prototype into a full run loop with progression systems",
            "• Added weighted event pool + flag/counter logic for branching narrative",
            "• Added many custom route images and scene backgrounds",
            "• Added MusicManager with scene-based BGM and final boss phase transitions",
            "• Improved combat readability, animation flow, and feedback",
            "• Increased run structure to 15 encounters for stronger arc pacing",
        ],
        0.8,
        1.9,
        6.1,
        4.8,
        13,
    )
    add_image_or_placeholder(s, img("resources/assets/routeimage/the_accord_reckoning.png"), 7.1, 1.9, 5.3, 4.2, "Act-end narrative payoff")


def slide_fun(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Player Experience")
    add_big_heading(s, "Why It Is Fun")
    add_card(s, "Meaningful Choices", "Events force trade-offs: safer now vs stronger later.", 0.8, 1.9, 5.7, 1.2, "🎲")
    add_card(s, "Build Variety", "Stats, equipment, modifiers, and boons create different run identities.", 0.8, 3.25, 5.7, 1.2, "🧩")
    add_card(s, "Tension + Payoff", "Harder acts, boss spikes, and recovery moments create pacing.", 0.8, 4.6, 5.7, 1.2, "🔥")
    add_image_or_placeholder(s, img("resources/assets/routeimage/dragon.png"), 7.0, 1.9, 5.4, 4.2, "Final boss encounter")


def slide_eval_axes(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Evaluation Alignment")
    add_big_heading(s, "Execution · Novelty · Game Feel")
    add_card(
        s,
        "Execution",
        "Complete playable loop, system integration, asset wiring, and polish over multiple iterations.",
        0.8,
        1.9,
        11.8,
        1.3,
        "✅",
    )
    add_card(
        s,
        "Novelty",
        "Identity/forgetting theme tied to mechanics through event flags, recurring arcs, and consequence-driven progression.",
        0.8,
        3.45,
        11.8,
        1.3,
        "🌫️",
    )
    add_card(
        s,
        "Game Feel",
        "Clearer combat feedback, custom visuals, route storytelling, and scene-specific music create stronger mood and impact.",
        0.8,
        5.0,
        11.8,
        1.3,
        "🎧",
    )


def slide_demo(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Demo")
    add_big_heading(s, "Live Demo Plan (12-Minute Friendly)")
    add_card(s, "1", "Main menu -> pre-run setup -> start run", 0.8, 1.9, 5.7, 1.0)
    add_card(s, "2", "Route choice + one branching narrative event", 0.8, 3.05, 5.7, 1.0)
    add_card(s, "3", "One combat sequence showing intent and skill flow", 0.8, 4.2, 5.7, 1.0)
    add_card(s, "4", "Boss segment (dragon) with phase music transition", 0.8, 5.35, 5.7, 1.0)
    add_image_or_placeholder(s, None, 7.0, 1.95, 5.4, 4.15, "Insert: 2-3 gameplay snapshots or a short recorded clip frame")


def slide_assets_audio(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Polish")
    add_big_heading(s, "Art, UI, and Audio Improvements")
    add_bullets(
        s,
        [
            "• New backgrounds: main menu, perk shop, traitor merchant",
            "• Event route image wiring across major story events",
            "• Boss 2 and dragon route images integrated",
            "• MusicManager autoload for scene BGM switching",
            "• Final boss phase-based BGM for stronger climax",
        ],
        0.8,
        1.95,
        6.0,
        4.6,
        13,
    )
    add_image_or_placeholder(s, img("resources/assets/background/perk_shop.png"), 7.0, 1.95, 2.6, 2.0)
    add_image_or_placeholder(s, img("resources/assets/background/traitor_merchant_background.png"), 9.85, 1.95, 2.6, 2.0)
    add_image_or_placeholder(s, img("resources/assets/routeimage/the_forsaken_message.png"), 7.0, 4.2, 5.45, 1.9)


def slide_risks(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    add_top_tag(s, "Final Check", RGBColor(248, 113, 113))
    add_big_heading(s, "Known Risks & Mitigation")
    add_card(
        s,
        "Balance can still feel hard",
        "Simulation trend shows punishing runs; for presentation we will show a curated strong run path and core fun moments.",
        0.8,
        1.95,
        11.8,
        1.35,
        "⚖️",
    )
    add_card(
        s,
        "Runtime check constraints",
        "Automated file/asset checks passed. Local live Godot launch depends on machine setup, so keep a backup recorded clip ready.",
        0.8,
        3.55,
        11.8,
        1.35,
        "🛠️",
    )
    add_card(
        s,
        "Presentation reliability",
        "Latest build should be uploaded to itch.io before presenting. Keep browser tab and backup video preloaded.",
        0.8,
        5.15,
        11.8,
        1.35,
        "📦",
    )


def slide_close(prs: Presentation) -> None:
    s = prs.slides.add_slide(prs.slide_layouts[6])
    add_dark_bg(s)
    icon = s.shapes.add_textbox(Inches(0.67), Inches(0.6), Inches(11.9), Inches(0.9))
    ip = icon.text_frame.paragraphs[0]
    ip.text = "🌲"
    ip.font.name = "Inter"
    ip.font.size = Pt(60)
    ip.font.color.rgb = WHITE
    ip.alignment = PP_ALIGN.CENTER

    t = s.shapes.add_textbox(Inches(0.67), Inches(2.0), Inches(11.9), Inches(1.0))
    p = t.text_frame.paragraphs[0]
    p.text = "Thank You"
    p.font.name = "Cinzel"
    p.font.size = Pt(44)
    p.font.bold = True
    p.font.color.rgb = TITLE
    p.alignment = PP_ALIGN.CENTER

    q = s.shapes.add_textbox(Inches(0.67), Inches(3.2), Inches(11.9), Inches(0.5))
    qp = q.text_frame.paragraphs[0]
    qp.text = "Questions?"
    qp.font.name = "Inter"
    qp.font.size = Pt(22)
    qp.font.color.rgb = TEXT
    qp.alignment = PP_ALIGN.CENTER

    c = s.shapes.add_textbox(Inches(0.67), Inches(6.75), Inches(11.9), Inches(0.3))
    cp = c.text_frame.paragraphs[0]
    cp.text = "Path of the Forsaken · Final Presentation"
    cp.font.name = "Inter"
    cp.font.size = Pt(9)
    cp.font.color.rgb = RGBColor(100, 116, 139)
    cp.alignment = PP_ALIGN.CENTER


def main() -> None:
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)

    slide_cover(prs)
    slide_concept(prs)
    slide_core_loop(prs)
    slide_new_since_week2(prs)
    slide_fun(prs)
    slide_eval_axes(prs)
    slide_assets_audio(prs)
    slide_demo(prs)
    slide_risks(prs)
    slide_close(prs)

    prs.save(str(OUT))
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
