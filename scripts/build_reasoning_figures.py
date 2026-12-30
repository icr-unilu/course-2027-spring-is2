#!/usr/bin/env python3
"""Build editable diagrams used by T-04--T-06; standard library only.
The shared agent/environment diagram is defined once in diagrams.typ.
"""
from pathlib import Path
from diagram_support import INK, ACCENT, text as txt, box, arrow as edge, save_svg
ROOT=Path(__file__).resolve().parents[1]

def save(group, name, body, h=380):
    save_svg(ROOT / 'images' / group / name, body, h)

s=box(20,35,270,75,'Beliefs')+box(365,35,270,75,'Goal / intention')+box(710,35,270,75,'Available actions')
s+=box(325,180,350,70,'Means–ends reasoning','#fff0df')+box(325,310,350,65,'Plan to attempt')
s+=edge('M155 115 L155 215 L315 215')+edge('M500 115 L500 170')+edge('M845 115 L845 215 L685 215')+edge('M500 255 L500 300')
save('T-04','means-ends.svg',s,405)

s=box(15,110,260,80,'Beliefs')+box(370,110,260,80,'Desires')+box(725,110,260,80,'Intentions')
s+=edge('M280 150 L360 150')+edge('M635 150 L715 150')
s+=txt(145,75,'Revise beliefs',27)+txt(500,75,'Generate options',27)+txt(855,75,'Filter and commit',27)
s+=edge('M855 195 L855 285 L145 285 L145 195')+txt(500,330,'Act, perceive the outcome, and reconsider',28)
save('T-04','bdi-cycle.svg',s,370)

s=box(45,110,280,80,'Observe / update')+box(360,110,280,80,'Deliberate / plan')+box(675,110,280,80,'Execute a step')
s+=edge('M330 150 L350 150')+edge('M645 150 L665 150')
s+=txt(185,75,'t₀',30)+txt(500,75,'t₁',30)+txt(815,75,'t₂',30)
s+='<path d="M70 280 L940 280" stroke="#eb811b" stroke-width="5"/>'+txt(500,330,'The environment may change throughout the whole interval.',27)
save('T-04','reasoning-time.svg',s,370)

# One relation per sale in the same batch, from The Blue Carbuncle.
sales = [("oakshott", "breckinridge"), ("breckinridge", "windigate")]
chains = [(a, b, d) for a, b in sales for c, d in sales if b == c]
(origin, dealer, customer), = chains
for direction in ("forward", "backward"):
    s = box(20, 45, 430, 80, f"sold({origin}, {dealer})")
    s += box(550, 45, 430, 80, f"sold({dealer}, {customer})")
    s += box(240, 255, 520, 80, f"two_steps({origin}, {customer})", "#fff0df")
    if direction == "forward":
        s += edge("M235 130 L395 245") + edge("M765 130 L605 245")
    else:
        s += edge("M395 250 L235 135") + edge("M605 250 L765 135")
    save("T-05", direction + "-chaining.svg", s, 365)


def successors(pair, atomic=False):
    """Two robots compete for one doorway. Each step schedules one robot."""
    for i, robot in enumerate("AB"):
        state, other = pair[i], pair[1-i]
        if state == "Outside" and other != "Inside":
            action, new = ("check + enter", "Inside") if atomic else ("check", "Ready")
        elif state == "Ready":
            action, new = "enter", "Inside"
        elif state == "Inside":
            action, new = "leave", "Outside"
        else:
            continue
        result = list(pair)
        result[i] = new
        yield f"{robot} · {action}", tuple(result)


def counterexample(atomic=False):
    """Breadth-first search returns a shortest violation or exhausts the states."""
    initial = ("Outside", "Outside")
    seen = {initial}
    queue = [[("Start", initial)]]
    for trace in queue:
        current = trace[-1][1]
        if current == ("Inside", "Inside"):
            return trace
        for action, target in successors(current, atomic):
            if target not in seen:
                queue.append([*trace, (action, target)])
                seen.add(target)
    return None


trace = counterexample()
assert len(trace) == 5 and counterexample(atomic=True) is None
s = txt(40, 112, "A") + txt(40, 201, "B")
for step, (action, pair) in enumerate(trace):
    x = 81 + 187*step
    s += txt(x+74, 37, action, 27)
    for row, state in enumerate(pair):
        y = 69 + 89*row
        fill = {"Outside": "#edf3f4", "Ready": "#fff0df", "Inside": "#c8e4de"}[state]
        s += box(x, y, 148, 67, state, "#ffd8c5" if step == len(trace)-1 else fill)
        if step:
            s += edge(f"M{x-36} {y+34} h29")
save("T-06", "model-checking.svg", s, 248)
