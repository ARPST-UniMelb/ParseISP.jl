"""Render the 2026 ISP data-flow diagrams used by the documentation as hand-laid SVG.

Run: python3 render.py   (writes *.svg next to this file; no dependencies)
"""

from pathlib import Path

HERE = Path(__file__).parent
FONT = "Inter, 'Helvetica Neue', Helvetica, Arial, sans-serif"

INK, MUTED, FAINT, LINE, PAPER, BORDER = (
    "#1D2127",
    "#5E6772",
    "#9AA3AD",
    "#8E98A3",
    "#FFFFFF",
    "#E6E2DA",
)
FAMILY = {
    "exist": ("#3A6788", "#EDF3F8", "Existing system"),
    "future": ("#A2670F", "#FBF2E2", "Future system"),
    "weather": ("#2C7564", "#E6F3EE", "Weather and operating traces"),
    "out": ("#262A31", "#262A31", "Output"),
    "conv": ("#5E6772", "#F1F2F4", "ParseISP convention"),
    "plexos": ("#6B4E9B", "#F2EDF8", "PLEXOS model"),
}
FAM = FAMILY


def tw(text, size, bold=False):
    return len(text) * size * (0.585 if bold else 0.54)


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


class Svg:
    def __init__(self, w, h):
        self.w, self.h, self.parts = w, h, []

    def add(self, s):
        self.parts.append(s)

    def text(
        self,
        x,
        y,
        s,
        size=12,
        fill=INK,
        weight=400,
        anchor="start",
        spacing=0,
        italic=False,
    ):
        extra = f' letter-spacing="{spacing}"' if spacing else ""
        style = ' font-style="italic"' if italic else ""
        self.add(
            f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" fill="{fill}" font-weight="{weight}" text-anchor="{anchor}"{extra}{style}>{esc(s)}</text>'
        )

    def label(self, x, y, s, fam):
        self.text(
            x,
            y,
            s.upper(),
            10.5,
            FAMILY[fam][0] if fam in FAMILY else fam,
            650,
            spacing=1.1,
        )

    def band(self, x, y, w, h, fam=None, title=None):
        fill = FAMILY[fam][1] if fam else "#F6F5F2"
        self.add(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="14" fill="{fill}" fill-opacity="0.55"/>'
        )
        if title:
            self.label(x + 16, y + 24, title, fam or MUTED)

    def box(self, x, y, w, title, sub=(), fam="exist", h=None):
        stroke, tint, _ = FAMILY[fam]
        h = h or (40 if not sub else 30 + 15 * len(sub))
        dark = fam == "out"
        self.add(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="9" fill="{tint if not dark else stroke}" stroke="{stroke}" stroke-width="1.2"/>'
        )
        if not dark:
            self.add(
                f'<rect x="{x}" y="{y + 9}" width="3.5" height="{h - 18}" rx="1.75" fill="{stroke}"/>'
            )
        ty = y + (25 if sub else h / 2 + 4.5)
        self.text(x + 16, ty, title, 13, "#FFFFFF" if dark else INK, 620)
        for i, line in enumerate(sub):
            self.text(
                x + 16, ty + 16 + 15 * i, line, 11.2, "#C8CDD4" if dark else MUTED
            )
        return (x, y, w, h)

    def chip(self, x, y, s, fam):
        stroke, _tint, _ = FAMILY[fam]
        w = tw(s, 11.5) + 30
        self.add(
            f'<rect x="{x}" y="{y}" width="{w:.1f}" height="26" rx="13" fill="{PAPER}" stroke="{stroke}" stroke-width="1.1"/>'
        )
        self.add(f'<circle cx="{x + 13}" cy="{y + 13}" r="3.6" fill="{stroke}"/>')
        self.text(x + 22, y + 17.2, s, 11.5, INK)
        return w

    def path(self, pts, dashed=False, arrow=True, color=LINE, r=9):
        d = f"M{pts[0][0]:.1f},{pts[0][1]:.1f}"
        for i in range(1, len(pts) - 1):
            (x0, y0), (x1, y1), (x2, y2) = pts[i - 1], pts[i], pts[i + 1]

            def toward(ax, ay, bx, by, k):
                dx, dy = bx - ax, by - ay
                n = max(abs(dx), abs(dy)) or 1
                k = min(k, n / 2)
                return ax + dx / n * k, ay + dy / n * k

            a = toward(x1, y1, x0, y0, r)
            b = toward(x1, y1, x2, y2, r)
            d += f" L{a[0]:.1f},{a[1]:.1f} Q{x1:.1f},{y1:.1f} {b[0]:.1f},{b[1]:.1f}"
        d += f" L{pts[-1][0]:.1f},{pts[-1][1]:.1f}"
        dash = ' stroke-dasharray="4 4"' if dashed else ""
        mark = ' marker-end="url(#arrow)"' if arrow else ""
        self.add(f'<path d="{d}" fill="none" stroke="{PAPER}" stroke-width="6"/>')
        self.add(
            f'<path d="{d}" fill="none" stroke="{color}" stroke-width="1.5"{dash}{mark}/>'
        )

    def note(self, x, y, s):
        self.text(x, y, s, 10.5, MUTED, italic=True)

    def save(self, name):
        head = (
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}" font-family="{FONT}">'
            f'<defs><marker id="arrow" viewBox="0 0 10 10" refX="8.5" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">'
            f'<path d="M1,1.2 L8.8,5 L1,8.8 Z" fill="{LINE}"/></marker></defs>'
            f'<rect x="0.5" y="0.5" width="{self.w - 1}" height="{self.h - 1}" rx="16" fill="{PAPER}" stroke="{BORDER}"/>'
        )
        (HERE / f"{name}.svg").write_text(head + "\n".join(self.parts) + "</svg>\n")


TAGS = {
    "IASR": ("exist", "IASR workbook"),
    "EV": ("exist", "EV workbook"),
    "Core": ("future", "Core outlook"),
    "PLEXOS": ("plexos", "PLEXOS model"),
    "Traces": ("weather", "ISP traces"),
    "Conv": ("conv", "ParseISP conventions"),
}


def rich(s, x, y, parts, size=12):
    """Draw one line from (text, colour, weight) parts."""
    spans = "".join(
        f'<tspan fill="{c}" font-weight="{w}">{esc(t)}</tspan>' for t, c, w in parts
    )
    s.add(
        f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" xml:space="preserve">{spans}</text>'
    )


# Step content shared by the data-flow diagram.
BLUE, ORANGE, PURPLE, GREEN = (
    FAM["exist"][0],
    FAM["future"][0],
    FAM["plexos"][0],
    FAM["weather"][0],
)
STEPS = [
    (
        "Existing and planned project",
        ["IASR", "PLEXOS"],
        [
            [("Existing units", INK, 650), (" run from the start.", INK, 400)],
            [
                ("Committed and anticipated", INK, 650),
                (" projects start on their ", INK, 400),
                ("IASR", BLUE, 650),
                (" commissioning date.", INK, 400),
            ],
            [
                ("Named solar and wind", INK, 650),
                (" take their ", INK, 400),
                ("PLEXOS", PURPLE, 650),
                (" capacity and trace.", INK, 400),
            ],
        ],
        ["Static", "Schedules"],
    ),
    (
        "Retirement",
        ["PLEXOS", "Core", "IASR"],
        [
            [
                ("The ", INK, 400),
                ("PLEXOS model", PURPLE, 650),
                (" gives each ", INK, 400),
                ("retiring", INK, 650),
                (" unit and its date.", INK, 400),
            ],
            [
                ("Core", ORANGE, 650),
                (" and ", INK, 400),
                ("IASR", BLUE, 650),
                (" confirm the list.", INK, 400),
            ],
        ],
        ["Schedules"],
    ),
    (
        "New entrant",
        ["Core", "IASR"],
        [
            [
                ("New capacity = ", INK, 650),
                ("Core capacity", ORANGE, 650),
                (" − ", INK, 650),
                ("IASR named capacity", BLUE, 650),
            ],
            [
                ("IASR", BLUE, 650),
                (
                    " gives the technology, cost, and unit size of each new unit.",
                    INK,
                    400,
                ),
            ],
        ],
        ["Static", "Schedules"],
    ),
    (
        "Network",
        ["IASR", "Core"],
        [
            [
                ("IASR", BLUE, 650),
                (" gives ", INK, 400),
                ("existing", INK, 650),
                (" transfer limits, ", INK, 400),
                ("committed", INK, 650),
                (" projects, and ", INK, 400),
                ("augmentation", INK, 650),
                (" options.", INK, 400),
            ],
            [("Core", ORANGE, 650), (" says when each upgrade is built.", INK, 400)],
        ],
        ["Static", "Schedules"],
    ),
    (
        "Demand response and EV",
        ["IASR", "EV", "Traces"],
        [
            [
                ("IASR", BLUE, 650),
                (" gives demand response and EV energy by region.", INK, 400),
            ],
            [
                ("The ", INK, 400),
                ("ISP traces", GREEN, 650),
                (" give EV charging by region.", INK, 400),
            ],
            [
                ("The ", INK, 400),
                ("EV workbook", BLUE, 650),
                (" gives coordinated charging energy.", INK, 400),
            ],
        ],
        ["Static", "Schedules"],
    ),
    (
        "Weather",
        ["Traces", "PLEXOS"],
        [
            [
                ("Demand, rooftop solar, solar, and wind follow ", INK, 400),
                ("historical weather years", GREEN, 650),
                (".", INK, 400),
            ],
            [("Demand = modelling demand − EV charging (EVVPP)", INK, 650)],
            [
                (
                    "EVVPP and interconnector losses (ICL) get their own schedules.",
                    INK,
                    400,
                )
            ],
            [
                ("Hydro inflows come from the ", INK, 400),
                ("PLEXOS model", PURPLE, 650),
                (".", INK, 400),
            ],
        ],
        ["Schedules"],
    ),
    (
        "Season",
        ["Traces"],
        [
            [
                ("The ", INK, 400),
                ("ISP timeslice trace", GREEN, 650),
                (" says when each region is in its summer or winter state.", INK, 400),
            ],
            [("That state switches generator, storage, and line ratings.", INK, 400)],
        ],
        ["Schedules"],
    ),
    (
        "Data centre",
        ["IASR"],
        [
            [
                ("IASR", BLUE, 650),
                (" gives annual data-centre energy by region.", INK, 400),
            ],
            [("Demand already includes it, so it is reported on its own.", INK, 400)],
        ],
        ["Schedules"],
    ),
    (
        "Gas",
        ["IASR", "PLEXOS", "Traces"],
        [
            [
                ("IASR", BLUE, 650),
                (
                    " gives pipelines, processing facilities, storage, and basins.",
                    INK,
                    400,
                ),
            ],
            [
                ("The ", INK, 400),
                ("PLEXOS model", PURPLE, 650),
                (" says which generators share each gas zone's limit.", INK, 400),
            ],
            [
                ("The ", INK, 400),
                ("ISP gas traces", GREEN, 650),
                (" give each zone's daily gas limit.", INK, 400),
            ],
        ],
        ["Static", "Schedules"],
    ),
    (
        "Hydrogen",
        ["IASR", "PLEXOS"],
        [
            [
                ("The ", INK, 400),
                ("PLEXOS model", PURPLE, 650),
                (" gives each electrolyser, its REZ, and its maximum load.", INK, 400),
            ],
            [
                ("IASR", BLUE, 650),
                (
                    " gives monthly hydrogen energy, fitted within that maximum load.",
                    INK,
                    400,
                ),
            ],
            [
                ("IASR", BLUE, 650),
                (" adds a constant baseload of 5.4% of each REZ's capacity.", INK, 400),
            ],
        ],
        ["Static", "Schedules"],
    ),
    (
        "Arc furnace",
        ["IASR"],
        [
            [
                ("IASR", BLUE, 650),
                (
                    " gives annual green-steel electricity by subregion, as a constant load.",
                    INK,
                    400,
                ),
            ],
        ],
        ["Schedules"],
    ),
]


def hop_path(xa, xb, y, over, r=4.5):
    """Horizontal path from xa to xb that bridges over each vertical line at the x positions in `over`."""
    d = f"M{xa:.1f},{y:.1f}"
    for c in over:
        d += f" L{c - r:.1f},{y:.1f} A{r},{r} 0 0 1 {c + r:.1f},{y:.1f}"
    return d + f" L{xb:.1f},{y:.1f}"


# ---------------------------------------------------------------- data flow
def diagram_data_flow():
    s = Svg(1165, 700)
    s.text(40, 44, "How ParseISP builds a 2026 ISP dataset", 14, INK, 650)
    # Steps (middle column).
    sx, sw = 360, 455
    order = [
        "Existing and planned project",
        "Network",
        "New entrant",
        "Retirement",
        "Demand response and EV",
        "Data centre",
        "Gas",
        "Hydrogen",
        "Arc furnace",
        "Weather",
        "Season",
    ]
    by = {st[0]: st for st in STEPS}
    feeds = {
        "IASR": [
            "Existing and planned project",
            "Network",
            "New entrant",
            "Retirement",
            "Demand response and EV",
            "Data centre",
            "Gas",
            "Hydrogen",
            "Arc furnace",
        ],
        "Core": [
            "Network",
            "New entrant",
            "Retirement",
        ],
        "PLEXOS": [
            "Existing and planned project",
            "Retirement",
            "Weather",
            "Gas",
            "Hydrogen",
        ],
        "EV": ["Demand response and EV"],
        "Traces": ["Demand response and EV", "Weather", "Season", "Gas"],
    }
    boxes, y = {}, 76
    for name in order:
        _, tags, lines, outs = by[name]
        h = 30 + 17 * len(lines) + 8
        h = max(h, 22 * len(tags) + 16, 58)
        boxes[name] = (sx, y, sw, h)
        y += h + 14
    total_h = y
    src_order = ["IASR", "Core", "PLEXOS", "EV", "Traces"]
    trunk = {"IASR": 258, "Core": 276, "PLEXOS": 294, "EV": 312, "Traces": 330}
    # Ports on each step's left edge, one per incoming source, in trunk order.
    for name in order:
        bx, byy, bw, bh = boxes[name]
        incoming = [k for k in src_order if name in feeds[k]]
        n = len(incoming)
        for i, k in enumerate(incoming):
            py = byy + bh / 2 + (i - (n - 1) / 2) * 16
            boxes.setdefault("ports", {})[(name, k)] = py
    # Each source sits level with one of its own ports, so its line runs straight into that branch.
    anchor = {
        "IASR": "Existing and planned project",
        "Core": "New entrant",
        "PLEXOS": "Retirement",
        "EV": "Demand response and EV",
        "Traces": "Weather",
    }
    src_boxes = {}
    for k in src_order:
        fam, long = TAGS[k]
        cy = boxes["ports"][(anchor[k], k)]
        src_boxes[k] = s.box(
            40, cy - 20, 190, long + ("*" if k == "IASR" else ""), fam=fam
        )
    # Horizontal runs (source stubs and branches) and vertical trunks, for crossing tests.
    horiz, vert = [], {}
    for k in src_order:
        bx, byy, bw, bh = src_boxes[k]
        ys = [boxes["ports"][(name, k)] for name in order if name in feeds[k]]
        sy = byy + bh / 2
        vert[k] = (min(ys + [sy]), max(ys + [sy]))
        horiz.append((k, sy, bx + bw, trunk[k], False))
        horiz += [(k, py, trunk[k], sx - 2, True) for py in ys]
    for k in src_order:
        top, bot = vert[k]
        s.add(
            f'<path d="M{trunk[k]},{top} L{trunk[k]},{bot}" fill="none" stroke="{FAM[TAGS[k][0]][0]}" stroke-width="1.6"/>'
        )
    for k, y, xa, xb, is_branch in horiz:
        color = FAM[TAGS[k][0]][0]
        over = sorted(
            trunk[j]
            for j in src_order
            if j != k and xa < trunk[j] < xb and vert[j][0] < y < vert[j][1]
        )
        mark = ' marker-end="url(#arrow)"' if is_branch else ""
        s.add(
            f'<path d="{hop_path(xa, xb, y, over)}" fill="none" stroke="{color}" stroke-width="1.6"{mark}/>'
        )
        # A junction dot only where the trunk splits into several branches.
        if is_branch and len(feeds[k]) > 1:
            s.add(f'<circle cx="{xa}" cy="{y}" r="2.6" fill="{color}"/>')
    # Step boxes.
    for name in order:
        bx, byy, bw, bh = boxes[name]
        _, tags, lines, outs = by[name]
        s.add(
            f'<rect x="{bx}" y="{byy}" width="{bw}" height="{bh}" rx="9" fill="{PAPER}" stroke="{BORDER}" stroke-width="1.2"/>'
        )
        s.text(bx + 16, byy + 22, name, 13, INK, 650)
        ly = byy + 40
        for parts in lines:
            rich(s, bx + 16, ly, parts, 11.2)
            ly += 17
    # Outputs.
    st = s.box(
        945,
        150,
        180,
        "Time Static",
        [
            "bus · line · storage",
            "demand · demand response",
            "thermal · hydro · renewables",
            "pipeline · basin",
            "electrolyser",
        ],
        "out",
        h=105,
    )
    sc = s.box(
        945,
        430,
        180,
        "Time Varying",
        [
            "unit counts · capacity",
            "availability · inflow",
            "demand · data-centre energy",
            "offtake limit",
            "electrolyser · furnace load",
        ],
        "out",
        h=105,
    )
    t_static, t_sched = 855, 885
    ys_st, ys_sc, sched_from = [], [], []
    for name in order:
        bx, byy, bw, bh = boxes[name]
        outs = by[name][3]
        both = len(outs) == 2
        if "Static" in outs:
            py = byy + bh / 2 - (7 if both else 0)
            ys_st.append(py)
            s.add(
                f'<path d="M{bx + bw},{py} L{t_static},{py}" fill="none" stroke="{INK}" stroke-width="1.4"/>'
            )
        if "Schedules" in outs:
            py = byy + bh / 2 + (7 if both else 0)
            ys_sc.append(py)
            sched_from.append(bx + bw)
    yst, ysc = st[1] + st[3] / 2, sc[1] + sc[3] / 2
    st_top, st_bot = min(ys_st + [yst]), max(ys_st + [yst])
    for xa, py in zip(sched_from, ys_sc):
        over = [t_static] if st_top < py < st_bot else []
        s.add(
            f'<path d="{hop_path(xa, t_sched, py, over)}" fill="none" stroke="{MUTED}" stroke-width="1.4" stroke-dasharray="5 3"/>'
        )
    s.add(
        f'<path d="M{t_static},{st_top} L{t_static},{st_bot}" fill="none" stroke="{INK}" stroke-width="1.4"/>'
    )
    s.add(
        f'<path d="M{t_static},{yst} L{st[0] - 2},{yst}" fill="none" stroke="{INK}" stroke-width="1.4" marker-end="url(#arrow)"/>'
    )
    s.add(
        f'<path d="M{t_sched},{min(ys_sc + [ysc])} L{t_sched},{max(ys_sc + [ysc])}" fill="none" stroke="{MUTED}" stroke-width="1.4" stroke-dasharray="5 3"/>'
    )
    s.add(
        f'<path d="M{t_sched},{ysc} L{sc[0] - 2},{ysc}" fill="none" stroke="{MUTED}" stroke-width="1.4" stroke-dasharray="5 3" marker-end="url(#arrow)"/>'
    )
    s.text(
        945,
        sc[1] + sc[3] + 22,
        "Solid: rows in static tables.",
        10.5,
        MUTED,
        italic=True,
    )
    s.text(
        945, sc[1] + sc[3] + 38, "Dashed: changes over time.", 10.5, MUTED, italic=True
    )
    s.note(
        40,
        total_h + 22,
        "* The 2019 and 2024 IASR workbooks are used to fill missing data.",
    )
    s.h = total_h + 42
    s.save("data-flow")


# ---------------------------------------------------------------- source to table
def diagram_source_to_table():
    rows = [
        (
            "IASR workbook",
            "exist",
            {
                "Bus",
                "Line",
                "Thermal",
                "Hydro",
                "VRE",
                "ESS",
                "s:Demand",
                "s:EVVPP",
                "s:Thermal",
                "s:Hydro",
                "s:VRE",
                "s:ESS",
                "s:Line",
                "s:DER",
                "Gas",
                "s:DataCentre",
            },
        ),
        ("EV workbook", "exist", {"s:EVVPP"}),
        ("2019 and 2024 IASR workbooks", "exist", {"Thermal"}),
        (
            "Core outlook",
            "future",
            {"VRE", "ESS", "s:Thermal", "s:VRE", "s:ESS", "s:Line"},
        ),
        (
            "PLEXOS model",
            "plexos",
            {"Gas", "s:Thermal", "s:Hydro", "s:VRE", "s:ESS"},
        ),
        (
            "ISP traces",
            "weather",
            {
                "s:Demand",
                "s:EVVPP",
                "s:Thermal",
                "s:Hydro",
                "s:VRE",
                "s:ESS",
                "s:Line",
                "s:Gas",
                "s:DER",
            },
        ),
        ("ParseISP conventions", "conv", {"Bus", "Demand", "EVVPP", "DER"}),
    ]
    static = [
        "Bus",
        "Demand",
        "EVVPP",
        "Line",
        "Thermal",
        "Hydro",
        "VRE",
        "ESS",
        "DER",
        "Gas",
    ]
    sched = [
        "Demand",
        "EVVPP",
        "Thermal",
        "Hydro",
        "VRE",
        "ESS",
        "Line",
        "DataCentre",
        "Gas",
        "DER",
    ]
    plain = {
        "EVVPP": "EV charging",
        "VRE": "Solar, wind",
        "ESS": "Storage",
        "DER": "Demand resp.",
        "DataCentre": "Data centre",
    }
    cw, rh, x0, y0, gap = 86, 48, 300, 140, 30
    W = x0 + cw * (len(static) + len(sched)) + gap + 30
    s = Svg(W, y0 + rh * len(rows) + 140)
    s.text(40, 46, "Which source feeds which output table", 17, INK, 650)
    xs = x0 + cw * len(static) + gap / 2
    s.text(
        x0 + cw * len(static) / 2,
        68,
        "STATIC TABLES",
        13,
        INK,
        700,
        "middle",
        spacing=1.1,
    )
    s.text(
        xs + gap / 2 + cw * len(sched) / 2,
        68,
        "SCHEDULES",
        13,
        INK,
        700,
        "middle",
        spacing=1.1,
    )
    cols = [(c, x0 + cw * i + cw / 2) for i, c in enumerate(static)]
    cols += [
        ("s:" + c, x0 + gap + cw * (len(static) + i) + cw / 2)
        for i, c in enumerate(sched)
    ]
    for keys in (("Thermal", "Hydro", "VRE"), ("s:Thermal", "s:Hydro", "s:VRE")):
        xsx = [cx for k, cx in cols if k in keys]
        a, b = xsx[0] - cw / 2 + 6, xsx[-1] + cw / 2 - 6
        s.add(
            f'<path d="M{a},{100} L{a},{94} L{b},{94} L{b},{100}" fill="none" stroke="{FAINT}" stroke-width="1.1"/>'
        )
        s.text((a + b) / 2, 90, "Generator", 12.5, MUTED, 600, "middle")
    for key, cx in cols:
        k = key.removeprefix("s:")
        s.text(cx, 124, plain.get(k, k), 13.5, INK, 600, "middle")
    for i, (name, fam, hits) in enumerate(rows):
        y = y0 + rh * i
        stroke, tint, _ = FAM[fam]
        s.add(
            f'<rect x="24" y="{y + 3}" width="{W - 48}" height="{rh - 6}" rx="8" fill="{tint}" fill-opacity="0.6"/>'
        )
        s.add(
            f'<rect x="24" y="{y + 3}" width="4" height="{rh - 6}" rx="2" fill="{stroke}"/>'
        )
        s.text(42, y + rh / 2 + 5, name, 14.5, INK, 600)
        for key, cx in cols:
            if key in hits:
                s.add(f'<circle cx="{cx}" cy="{y + rh / 2}" r="10.5" fill="{stroke}"/>')
    ybot = y0 + rh * len(rows)
    s.add(
        f'<line x1="{xs}" y1="70" x2="{xs}" y2="{ybot}" stroke="{BORDER}" stroke-width="1.4"/>'
    )
    yl = ybot + 28
    s.add(f'<circle cx="48" cy="{yl - 4}" r="7" fill="{MUTED}"/>')
    s.text(
        62,
        yl,
        "The source contributes to that part of the dataset. Schedules record how values change over time.",
        13.5,
        MUTED,
    )
    s.text(
        42,
        yl + 24,
        "PLEXOS model: retiring units and dates, hydro inflows, and the generators in each gas zone. ISP traces: demand, EV charging, interconnector losses, rooftop solar, solar, wind, the seasonal timeslice, and daily gas limits.",
        13,
        MUTED,
        italic=True,
    )
    s.text(
        42,
        yl + 64,
        "IASR workbook for Bus and demand: regional reference nodes, and each subregion's share of EV charging.",
        13,
        MUTED,
        italic=True,
    )
    s.text(
        42,
        yl + 44,
        "Core outlook and IASR combine for new entrants: new capacity = Core capacity − IASR named capacity.",
        13,
        MUTED,
        italic=True,
    )
    s.save("source-to-table")


# ---------------------------------------------------------------- RefYear5000
# AEMO 2026 ISP PLEXOS Model Instructions, Table 1: token = FY-ending year (2015 = 2014-15).
TABLE1 = [2015] + list(range(2011, 2025)) + [2025]
HYDRO = ["2007"] + list(range(2011, 2025)) + [2020]
# The PLEXOS model rooftop PV trace differs from Table 1 here; ParseISP follows the model trace.
ROOFTOP = TABLE1[:14] + [2019, 2018]


def fy(end):
    return f"{end - 1}–{str(end)[2:]}"


def ramp(token):
    if token == "2007":
        return "#E8D5AE", INK
    k = (int(token) - 2011) / 14
    lo, hi = (0xDD, 0xEF, 0xE9), (0x1F, 0x5E, 0x50)
    c = tuple(round(lo[i] + (hi[i] - lo[i]) * k) for i in range(3))
    return "#{:02X}{:02X}{:02X}".format(*c), ("#FFFFFF" if k > 0.45 else INK)


def diagram_refyear5000():
    years = list(range(2025, 2051))
    seq = lambda tab: [tab[(y - 2025) % 16] for y in years]
    tracks = [
        ("Reference", [("Demand", seq(TABLE1)), ("Rooftop PV", seq(ROOFTOP))]),
        ("VRE", [("Solar and wind", seq(TABLE1))]),
        ("Hydro", [("Hydro inflow", seq(HYDRO))]),
    ]
    cw, th, x0 = 34, 28, 200
    s = Svg(x0 + cw * len(years) + 40, 470)
    s.text(
        40,
        44,
        "RefYear5000 · source weather year for each financial year",
        14,
        INK,
        650,
    )
    s.text(
        40,
        64,
        "Each financial year runs 1 July to 30 June. Cells show the AEMO RefYear token: 2015 = 2014–15 weather.",
        11.5,
        MUTED,
    )
    yax = 96
    for i, y in enumerate(years):
        if (y - 2025) % 5 == 0:
            s.text(x0 + cw * i + cw / 2, yax, fy(y + 1), 10.5, MUTED, 500, "middle")
    bx1, bx2 = x0, x0 + cw * 16
    s.add(
        f'<path d="M{bx1 + 2},{yax + 16} L{bx1 + 2},{yax + 10} L{bx2 - 2},{yax + 10} L{bx2 - 2},{yax + 16}" fill="none" stroke="{FAINT}" stroke-width="1.2"/>'
    )
    s.add(
        f'<text x="{(bx1 + bx2) / 2:.1f}" y="{yax + 30}" font-size="10.5" fill="{MUTED}" font-weight="600" text-anchor="middle">16-year cycle</text>'
    )
    s.add(
        f'<text x="{bx2 + 8:.1f}" y="{yax + 30}" font-size="10.5" fill="{MUTED}" font-weight="600">cycle repeats</text>'
    )
    y = yax + 46
    outlines = []
    for group, rows in tracks:
        s.label(40, y + 18, group, "weather")
        for name, vals in rows:
            s.text(x0 - 14, y + th / 2 + 4.5, name, 12, INK, 560, "end")
            for i, v in enumerate(vals):
                fill, txt = ramp(str(v))
                s.add(
                    f'<rect x="{x0 + cw * i + 1}" y="{y}" width="{cw - 2}" height="{th}" rx="4" fill="{fill}"/>'
                )
                s.text(
                    x0 + cw * i + cw / 2,
                    y + th / 2 + 3.8,
                    str(v),
                    9.8,
                    txt,
                    600,
                    "middle",
                )
                if name == "Rooftop PV" and v != TABLE1[(years[i] - 2025) % 16]:
                    outlines.append((x0 + cw * i + 1, y))
            y += th + 6
        y += 14
    for ox, oy in outlines:
        s.add(
            f'<rect x="{ox - 1.5}" y="{oy - 1.5}" width="{cw + 1}" height="{th + 3}" rx="5" fill="none" stroke="{FAMILY["future"][0]}" stroke-width="2"/>'
        )
    y += 6
    s.add(
        f'<rect x="{x0}" y="{y}" width="{cw - 2}" height="14" rx="3" fill="none" stroke="{FAMILY["future"][0]}" stroke-width="2"/>'
    )
    s.text(
        x0 + cw + 6,
        y + 11,
        "PLEXOS model trace differs from the report's Table 1 (2024, 2025). ParseISP follows the PLEXOS model trace.",
        11,
        MUTED,
    )
    fill, _ = ramp("2007")
    s.add(
        f'<rect x="{x0 + 700}" y="{y}" width="{cw - 2}" height="14" rx="3" fill="{fill}"/>'
    )
    s.text(x0 + 700 + cw + 6, y + 11, "dry hydro year", 11, MUTED)
    y += 30
    lab = "Assembled from reference-year traces"
    s.label(x0, y + 10, lab, "weather")
    xx = x0 + len(lab) * 8.4 + 14
    s.text(xx, y + 10, "demand · rooftop PV · solar · wind", 11.5, INK)
    lab2 = "Published by AEMO"
    s.label(x0 + 600, y + 10, lab2, MUTED)
    s.text(
        x0 + 600 + len(lab2) * 8.4 + 14,
        y + 10,
        "hydro inflow (no per-year files)",
        11.5,
        INK,
    )
    s.h = y + 34
    s.save("refyear5000")


if __name__ == "__main__":
    for f in (diagram_data_flow, diagram_source_to_table, diagram_refyear5000):
        f()
