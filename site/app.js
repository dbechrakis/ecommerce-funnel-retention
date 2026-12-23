// Draws the page from data.js, which scripts/build_site.py writes out of the committed results.
{
  "use strict";
  const $ = (id) => document.getElementById(id);
  const table = ({ columns, rows }) => rows.map((r) => Object.fromEntries(columns.map((c, i) => [c, r[i]])));
  const pct = (x, digits = 1) => `${(100 * x).toFixed(digits)}%`;
  const el = (tag, text = "", cls = "") => Object.assign(document.createElement(tag), { textContent: text, className: cls });
  const svg = (tag, attrs = {}, text) => {
    const node = document.createElementNS("http://www.w3.org/2000/svg", tag);
    for (const [k, v] of Object.entries(attrs)) node.setAttribute(k, v);
    if (text !== undefined) node.textContent = text;
    return node;
  };
  const day = (d, options = { day: "numeric", month: "short" }) => new Date(`${d}T12:00:00Z`).toLocaleDateString("en-GB", { timeZone: "UTC", ...options });
  const STEPS = [["product", "Saw a product"], ["cart", "Added to cart"], ["checkout", "Began checkout"], ["payment", "Entered payment"], ["purchase", "Bought"]];
  const NAMES = Object.fromEntries(STEPS);
  const SPLIT = "2020-12-20";
  const { findings: F } = DATA, funnel = table(DATA.funnel), tracking = table(DATA.tracking);

  $("h-before").textContent = pct(F.all.before, 2);
  $("h-after").textContent = pct(F.all.after, 2);
  const rate = (i) => F.all.counts[i].cart / F.all.counts[i].product;
  $("lead").textContent = `About ${Math.round(100 * F.all.parts.cart.share_of_change)}% of the fall is one step. Of the visits that saw a product, ${pct(rate(0), 0)} went on to the cart before, and ${pct(rate(1), 0)} after. The purchase rate fell for new and returning visitors, and on desktop and mobile.`;

  // Funnel
  const totals = (rows) => ["visits", ...STEPS.map(([k]) => k)].reduce((all, k) => ({ ...all, [k]: rows.reduce((n, r) => n + r[k], 0) }), {});
  for (const id of ["visitor_type", "device", "first_channel"]) {
    const values = [...new Set(funnel.map((r) => r[id]))].sort();
    $(id).append(new Option("All", ""), ...values.map((v) => new Option(v[0].toUpperCase() + v.slice(1), v)));
    $(id).addEventListener("change", drawFunnel);
  }
  function drawFunnel() {
    const rows = funnel.filter((r) => ["visitor_type", "device", "first_channel"].every((k) => !$(k).value || r[k] === $(k).value));
    const [a, b] = [totals(rows.filter((r) => r.day < SPLIT)), totals(rows.filter((r) => r.day >= SPLIT))];
    const max = Math.max(a.product / a.visits, b.product / b.visits);
    $("funnel").replaceChildren(...STEPS.map(([key, name], i) => {
      const row = el("div", "", "row"), bars = el("div"), previous = i ? STEPS[i - 1][0] : "visits";
      for (const t of [a, b]) {
        const bar = el("div", "", "bar"), fill = el("i");
        fill.style.width = `${(t[key] / t.visits / max) * 100}%`;
        bar.append(fill, el("span", `${pct(t[key] / t.visits, 2)} (${t[key].toLocaleString("en")})`));
        bars.append(bar);
      }
      const from = i ? "of the step before" : "of all visits";
      row.append(el("b", name), bars, el("span", `${pct(a[key] / a[previous], 0)}, then ${pct(b[key] / b[previous], 0)} ${from}`, "from"));
      return row;
    }));
    const [x, y] = [a.purchase / a.visits, b.purchase / b.visits];
    const few = Math.min(a.purchase, b.purchase) < 50;
    $("reading").textContent = few
      ? `Only ${a.purchase} and ${b.purchase} purchases in this group, too few to compare.`
      : `In this group ${pct(x, 2)} of visits bought until 19 December and ${pct(y, 2)} from 20 December. That is ${Math.abs(Math.round(100 * (y / x - 1)))}% ${y < x ? "lower" : "higher"}.`;
  }
  drawFunnel();

  // Parts of the change
  const width = (node) => Math.max(300, Math.round(node.clientWidth));
  function drawParts() {
    const W = width($("parts")), left = W < 560 ? 116 : 150, right = 64, H = 5 * 44 + 28;
    const parts = STEPS.map(([k, name]) => [name, F.all.parts[k]]);
    const lo = Math.min(...parts.map(([, p]) => p.interval[0])), hi = Math.max(...parts.map(([, p]) => p.interval[1]));
    const x = (v) => left + ((v - lo) / (hi - lo)) * (W - left - right);
    const g = svg("svg", { viewBox: `0 0 ${W} ${H}`, role: "img", "aria-label": parts.map(([n, p]) => `${n} ${(100 * p.points).toFixed(2)} points`).join(", ") });
    parts.forEach(([name, p], i) => {
      const y = 20 + i * 44, [from, to] = [x(Math.min(0, p.points)), x(Math.max(0, p.points))];
      g.append(svg("text", { x: 0, y: y + 5 }, name));
      g.append(svg("rect", { x: from, y: y - 9, width: to - from, height: 18, rx: 3, fill: "var(--part)" }));
      g.append(svg("line", { class: "ci", x1: x(p.interval[0]), x2: x(p.interval[1]), y1: y, y2: y }));
      const label = `${p.points > 0 ? "+" : "−"}${Math.abs(100 * p.points).toFixed(2)}`;
      g.append(svg("text", { x: x(Math.max(0, p.interval[1])) + 8, y: y + 5 }, label));
    });
    g.append(svg("line", { class: "axis", x1: x(0), x2: x(0), y1: 4, y2: H - 28 }));
    $("parts").replaceChildren(g);
  }
  const mix = F.mix;
  $("who").textContent = `A different crowd explains little of it. More new visitors, who buy less, account for ${Math.round(100 * mix.visitor_type.share_of_change)}% of the fall, and a different split of devices for ${Math.abs(Math.round(100 * mix.device.share_of_change))}%. The rate fell on desktop (${pct(mix.device.rates.desktop[0], 2)} to ${pct(mix.device.rates.desktop[1], 2)}) and on mobile (${pct(mix.device.rates.mobile[0], 2)} to ${pct(mix.device.rates.mobile[1], 2)}) alike, which speaks against one broken page.`;

  // Days
  const tip = $("tip");
  function drawDays() {
    const node = $("days"), W = width(node), left = 40, right = 8, H = 170, count = tracking.length;
    const x = (i) => left + (i / (count - 1)) * (W - left - right);
    const reliable = tracking.findIndex((r) => r.funnel_is_reliable), cut = tracking.findIndex((r) => r.day === SPLIT);
    const charts = [["Visits that saw a product and have a cart event", (r) => r.visits_with_cart / r.visits_with_product], ["Visits that ended in a purchase", (r) => r.visits_with_purchase / r.visits]];
    node.replaceChildren(...charts.map(([title, value], c) => {
      const values = tracking.map(value), step = c ? 0.01 : 0.2, top = step * Math.ceil(Math.max(...values) / step);
      const y = (v) => 40 + (1 - v / top) * (H - 40);
      const g = svg("svg", { viewBox: `0 0 ${W} ${H + 30}`, role: "img", tabindex: 0, "aria-label": `${title}, by day. Arrow keys read single days.` });
      g.append(svg("text", { x: 0, y: 16, "font-weight": 600, style: "font-weight:600" }, title));
      for (let v = 0; v <= top + 1e-9; v += step) g.append(svg("line", { class: "grid", x1: left, x2: W - right, y1: y(v), y2: y(v) }), svg("text", { class: "s", x: left - 8, y: y(v) + 5, "text-anchor": "end" }, pct(v, 0)));
      if (!c) g.append(svg("rect", { class: "gap", x: left, y: 40, width: x(reliable) - left, height: H - 40 }), svg("text", { x: left + 8, y: 58 }, W < 560 ? "Gap" : "Carts not recorded reliably"));
      g.append(svg("line", { class: "cut", x1: x(cut), x2: x(cut), y1: 40, y2: H }));
      if (c) g.append(svg("text", { x: x(cut) + 6, y: 52 }, "20 Dec"));
      g.append(svg("path", { class: "l", d: values.map((v, i) => `${i ? "L" : "M"}${x(i).toFixed(1)} ${y(v).toFixed(1)}`).join("") }));
      tracking.forEach((r, i) => { if (r.day.endsWith("-01")) g.append(svg("text", { class: "s", x: x(i), y: H + 20 }, day(r.day, { month: "short", year: "numeric" }))); });
      const cross = svg("line", { class: "cross", y1: 40, y2: H, visibility: "hidden" }), dot = svg("circle", { class: "dot", r: 5, visibility: "hidden" });
      g.append(cross, dot, svg("rect", { x: left, y: 30, width: W - left - right, height: H - 30, fill: "transparent" }));
      let at = cut;
      const show = (i) => {
        at = Math.max(0, Math.min(count - 1, i));
        cross.setAttribute("x1", x(at)); cross.setAttribute("x2", x(at)); dot.setAttribute("cx", x(at)); dot.setAttribute("cy", y(values[at]));
        cross.setAttribute("visibility", "visible"); dot.setAttribute("visibility", "visible");
        const box = g.getBoundingClientRect();
        tip.textContent = `${day(tracking[at].day, { weekday: "short", day: "numeric", month: "short" })}: ${pct(values[at], c ? 2 : 1)}`;
        tip.hidden = false;
        const px = box.left + (x(at) / W) * box.width;
        tip.style.left = `${Math.min(px + 12, innerWidth - tip.offsetWidth - 8)}px`;
        tip.style.top = `${box.top + 26}px`;
      };
      const hide = () => { tip.hidden = true; cross.setAttribute("visibility", "hidden"); dot.setAttribute("visibility", "hidden"); };
      g.addEventListener("pointermove", (e) => { const box = g.getBoundingClientRect(); show(Math.round((((e.clientX - box.left) / box.width) * W - left) / (W - left - right) * (count - 1))); });
      g.addEventListener("pointerleave", hide); g.addEventListener("blur", hide);
      g.addEventListener("keydown", (e) => { const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (d) { e.preventDefault(); show(at + d); } });
      return g;
    }));
  }
  const draw = () => { drawParts(); drawDays(); };
  draw();
  let last = innerWidth;
  addEventListener("resize", () => { if (innerWidth !== last) { last = innerWidth; draw(); } });
  addEventListener("scroll", () => { tip.hidden = true; }, { passive: true });

  // Return
  const weeks = table(DATA.return_weeks), cohorts = [...new Set(weeks.map((r) => r.cohort_week))], most = Math.max(...weeks.map((r) => r.weeks_later));
  const line = (cells, tag = "td") => { const tr = el("tr"); tr.append(...cells.map((c, i) => (c instanceof Node ? c : el(i && tag === "td" ? "td" : "th", c)))); return tr; };
  $("cohorts").append(line(["First seen in the week of", "Visitors", ...Array.from({ length: most }, (_, i) => (i ? `${i + 1}` : "1 week later"))], "th"));
  for (const c of cohorts) {
    const own = weeks.filter((r) => r.cohort_week === c);
    $("cohorts").append(line([day(c, { day: "numeric", month: "long" }), own[0].visitors.toLocaleString("en"), ...Array.from({ length: most }, (_, i) => {
      const cell = own.find((r) => r.weeks_later === i + 1), td = el("td");
      if (cell) { const v = cell.returned / cell.visitors; td.textContent = pct(v); td.style.background = `rgb(var(--cell) / ${Math.min(0.55, v * 5).toFixed(2)})`; }
      return td;
    })]));
  }
  const pooled = (w) => { const r = weeks.filter((c) => c.weeks_later === w); return r.reduce((n, c) => n + c.returned, 0) / r.reduce((n, c) => n + c.visitors, 0); };
  const kinds = Object.fromEntries(table(DATA.conversion).filter((r) => r.dimension === "visitor_type").map((r) => [r.segment, r]));
  const share = kinds.returning.purchases / (kinds.returning.purchases + kinds.new.purchases), visits = kinds.returning.visits / (kinds.returning.visits + kinds.new.visits);
  $("return-text").textContent = `${pct(pooled(1))} of new visitors were seen again in the week after their first day, and ${pct(pooled(4))} in the fourth week. The few who return matter: returning visitors made ${pct(visits, 0)} of the visits and ${pct(share, 0)} of the visits with a purchase.`;
  const FIRST = ["Only looked around", "Saw a product", "Added to cart", "Began checkout", "Entered payment", "Bought"];
  $("first").append(line(["Furthest step of the first visit", "Visitors", "Came back", "Bought on a later visit"], "th"), ...table(DATA.return_by_first_visit).map((r) => line([FIRST[r.furthest_step], r.visitors.toLocaleString("en"), pct(r.returned / r.visitors), pct(r.bought_later / r.visitors)])));

  const { cart, purchase } = F.test_for_a_10_percent_lift;
  $("next").textContent = `Test the product page, and judge the test on carts first. At the rate after the holidays, finding a 10% better cart rate takes about ${Math.ceil(cart.days / 7)} weeks of traffic. Finding a 10% better purchase rate directly takes about ${Math.round(purchase.days / 7)} weeks. Purchases should still be watched, because more carts only matter if they are paid for.`;
}
