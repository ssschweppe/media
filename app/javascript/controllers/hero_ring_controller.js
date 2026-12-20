import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    let animation
    const original = this.element.innerHTML
  const NS = 'http://www.w3.org/2000/svg';
  const $ = id => document.getElementById(id);
  const svg = $('scene'), back = $('back'), front = $('front'), cat = $('cat');
  const ringBack = $('ringBack'), ringFront = $('ringFront');
  const face = $('face'), nose = $('nose'), pupilL = $('pupilL'), pupilR = $('pupilR');

  /* ---------- камера ----------
     Мир: Y вверх, кольцо радиуса R лежит в плоскости y = 0 вокруг кота.
     Камера поднята над кольцом (угол A к центру, расстояние DIST). */
  const R = 1000;
  const A = 22.5 * Math.PI/180;        // наклон камеры
  const DIST = 6 * R;                  // расстояние до центра (чем меньше, тем сильнее перспектива)
  const N = 6;                         // листов
  // размеры листа: вертикально 347×464 (как карточка), горизонтально — карточка повёрнута на 90°
  const BASE_SPAN = 0.40;              // ширина вертикального листа, радианы дуги
  let SPAN, PH, LAND = null, PAPERS_READY = false;
  function setOrient(land){
    if (land === LAND) return;
    LAND = land;
    SPAN = land ? BASE_SPAN * 464/347 : BASE_SPAN;
    PH   = land ? BASE_SPAN * R : BASE_SPAN * R * 464/347;
    if (PAPERS_READY)
      papers.forEach(p => p.parts.forEach(pt => pt.strips.forEach((im, k) =>
        im.setAttribute('clip-path', `url(#${land ? 'row' : 'strip'}${k})`))));
  }
  setOrient(false);
  const BELOW = 0.45;                  // какая доля листа ниже кольца
  const SPEED = 0.12;                  // рад/с
  const BOB = 0;               // покачивание кольца вверх-вниз

  const sinA = Math.sin(A), cosA = Math.cos(A);
  const cam = [0, DIST*sinA, -DIST*cosA];
  // камера со «сдвигом объектива»: смотрит горизонтально, поэтому вертикали листов остаются вертикальными
  const fwd = [0, 0, 1], up = [0, 1, 0];
  const V = { ox:816, oy:410, F:1, cx:816, cy:503, half:833 };

  function proj(x, y, z){
    const dx = x - cam[0], dy = y - cam[1], dz = z - cam[2];
    const zc = dy*fwd[1] + dz*fwd[2];
    const yc = dy*up[1] + dz*up[2];
    return [V.ox + V.F*dx/zc, V.oy - V.F*yc/zc, zc];
  }

  // Подгонка под поле v2 (1172×876): центр кольца 572/478, полуширина 586; кот крупнее относительно кольца
  const VBW = 1172, VBH = 876;
  // пунктирные направляющие из центра сцены до краёв фрейма (как на чертеже)
  function drawGuides(fx, visW, visH){
    const cx = V.cx, cy = proj(0, 0, 0)[1];
    const box = [fx, 0, fx + visW, visH];
    const hit = (dx, dy) => { let t = Infinity;
      if (dx > 0) t = Math.min(t, (box[2]-cx)/dx); if (dx < 0) t = Math.min(t, (box[0]-cx)/dx);
      if (dy > 0) t = Math.min(t, (box[3]-cy)/dy); if (dy < 0) t = Math.min(t, (box[1]-cy)/dy);
      return [cx + dx*t, cy + dy*t]; };
    let d = '';
    for (const a of [0, 30, 90, 150, 180, 210, 270, 330]){
      const r = a*Math.PI/180, p = hit(Math.cos(r), Math.sin(r));
      d += `M${cx.toFixed(1)} ${cy.toFixed(1)}L${p[0].toFixed(1)} ${p[1].toFixed(1)}`;
    }
    $('guides').innerHTML = `<path d="${d}"/>`;
  }
  function fit(){
    // как в хиро v7-1, направление «Сцена»: поле справа от заголовка на всю высоту экрана
    const r = svg.getBoundingClientRect(); if (!r.width) return;
    const aspect = r.width / r.height;
    const visW = aspect < VBW/VBH ? VBH * aspect : VBW;
    const visH = aspect < VBW/VBH ? VBH : VBW / aspect;
    const mobile = window.matchMedia("(max-width: 1024px)").matches;
    // масштаб сцены под видимую часть поля (поле тянется на высоту экрана)
    const sc = Math.min(visW/VBW, visH/VBH);
    V.half = visW * (mobile ? 0.45 : 0.56);   // ось шире поля
    V.cx = 586 + (mobile ? 0 : 50 * visW / r.width);
    V.cy = (mobile ? 425 : visH/2 + 40*sc) + 30*sc;
    V.F = 1; V.ox = 0; V.oy = 0;
    V.F = V.half / proj(R, 0, 0)[0];
    V.ox = V.cx;
    const yf = proj(0,0,-R)[1], yb = proj(0,0,R)[1];
    V.oy = V.cy - (yf + yb)/2;
    const k = 10.2 * (mobile ? visW*0.45/586 : sc) * 0.85;
    const fx = VBW/2 - visW/2;
    drawGuides(fx, visW, visH);
    cat.setAttribute('transform', `translate(${(V.cx - 17*k/10.2 - 39.75*k).toFixed(1)} ${(V.cy - 346*k/10.2 - 3.98*k).toFixed(1)}) scale(${k.toFixed(3)})`);
  }


  /* Силуэт цилиндра: углы, где лучи камеры касаются кольца.
     По ним делим кольцо и листы на «заднюю» и «переднюю» части. */
  const dc = DIST*cosA, phiC = -Math.PI/2, dPhi = Math.acos(R/dc);
  const SIL1 = phiC - dPhi, SIL2 = phiC + dPhi;  // передняя дуга: (SIL1, SIL2)
  const norm = a => { a = (a - SIL1) % (2*Math.PI); return a < 0 ? a + 2*Math.PI : a; }; // 0..2π от SIL1
  const FRONT_LEN = SIL2 - SIL1;
  const isFront = a => norm(a) < FRONT_LEN;

  const f1 = n => n.toFixed(1);
  function arc(a0, a1, y, steps){
    const p = [];
    for (let i=0;i<=steps;i++){ const a = a0 + (a1-a0)*i/steps; p.push(proj(R*Math.cos(a), y, R*Math.sin(a))); }
    return p;
  }
  const pathOf = (pts, close) => 'M' + pts.map(q => f1(q[0])+' '+f1(q[1])).join('L') + (close ? 'Z' : '');

  /* ---------- иллюстрация на полу «Сцены» ----------
     Круговая диаграмма «из чего складывается цена»: доли, шкала-линейка по краю
     и пунктир. Рисуется в координатах пола и каждая точка проходит через ту же
     камеру, что кольцо и листы, поэтому рисунок лежит на сцене в перспективе. */
  const PIE_R = 0.8 * R;
  const SLICES = [0.18, 0.20, 0.22, 0.12, 0.28];         // доли цены: оранжевая, штриховка, пусто, тёмная, пусто
  const PIE_ROT = Math.PI + 0.19;   // оранжевая доля спереди слева, её не закрывает кот
  const pie = $('pie');
  const pieEl = (cls) => { const e = document.createElementNS(NS, 'path'); e.setAttribute('class', cls); pie.appendChild(e); return e; };
  const pieFill = SLICES.map((_, i) => pieEl(i === 0 ? 'or' : i === 3 ? 'dk' : 'ln'));
  const pieHatch = pieEl('thin'), pieDash = pieEl('thin'), pieTicks = pieEl('thin'), pieRims = pieEl('ln'), pieSpokes = pieEl('ln'), pieHub = pieEl('ln');
  pieDash.setAttribute('stroke-dasharray', '10 9');
  pieHub.style.fill = 'var(--floor)';
  pieEl('');  // запас
  function drawPie(fy){
    const P = (r, a) => proj(r*Math.cos(a), fy, r*Math.sin(a));
    const circ = (r, n) => { const q = []; for (let i=0;i<=n;i++) q.push(P(r, i/n*2*Math.PI)); return pathOf(q, true); };
    const r0 = PIE_R*0.36, r1 = PIE_R*0.78;
    let a = PIE_ROT, spokes = '', hatch = '';
    SLICES.forEach((s, i) => {
      const b = a + s*2*Math.PI, q = [], n = Math.max(8, Math.round(s*120));
      for (let k=0;k<=n;k++) q.push(P(r1, a + (b-a)*k/n));
      for (let k=n;k>=0;k--) q.push(P(r0, a + (b-a)*k/n));
      pieFill[i].setAttribute('d', pathOf(q, true));
      spokes += pathOf([P(r0, a), P(PIE_R*0.9, a)]);
      if (i === 1){   // штриховка дугами
        for (let r = r0 + 34; r < r1 - 10; r += 34){ const h = []; for (let k=0;k<=n;k++) h.push(P(r, a + (b-a)*k/n)); hatch += pathOf(h); }
      }
      a = b;
    });
    pieHatch.setAttribute('d', hatch);
    pieSpokes.setAttribute('d', spokes);
    pieRims.setAttribute('d', circ(r1, 160) + circ(PIE_R, 180));
    pieDash.setAttribute('d', circ(PIE_R*0.9, 180));
    let ticks = '';
    for (let i=0;i<72;i++){ const t = i/72*2*Math.PI, l = i % 6 ? 0.035 : 0.075; ticks += pathOf([P(PIE_R, t), P(PIE_R*(1-l), t)]); }
    pieTicks.setAttribute('d', ticks);
    pieHub.setAttribute('d', circ(r0, 60));
  }

  /* ---------- листы-карточки ----------
     Картинка натягивается на изогнутый лист полосками: каждая вертикальная полоска
     картинки — аффинное преобразование на свой кусочек цилиндра. Вертикали камеры
     вертикальны, поэтому 24 полоски дают перспективу без заметных швов. */
  const CARDS = JSON.parse(this.element.dataset.cards)
  const IW = 347, IH = 464;            // размер карточки в макете
  const NS_STRIPS = 24;

  // общие клипы полосок в координатах картинки (с небольшим нахлёстом против швов)
  const defs = svg.querySelector('defs');
  for (let i=0;i<NS_STRIPS;i++){
    // строки — для горизонтального положения
    const cr = document.createElementNS(NS, 'clipPath');
    cr.id = 'row' + i;
    const rr = document.createElementNS(NS, 'rect');
    rr.setAttribute('y', (i*IH/NS_STRIPS - 0.8).toFixed(2));
    rr.setAttribute('height', (IH/NS_STRIPS + 1.6).toFixed(2));
    rr.setAttribute('x', -1); rr.setAttribute('width', IW + 2);
    cr.appendChild(rr); defs.appendChild(cr);
    const cp = document.createElementNS(NS, 'clipPath');
    cp.id = 'strip' + i;
    const r = document.createElementNS(NS, 'rect');
    r.setAttribute('x', (i*IW/NS_STRIPS - 0.8).toFixed(2));
    r.setAttribute('width', (IW/NS_STRIPS + 1.6).toFixed(2));
    r.setAttribute('y', -1); r.setAttribute('height', IH + 2);
    cp.appendChild(r); defs.appendChild(cp);
  }

  // каждый лист может делиться силуэтом на 2 куска; у куска своя заливка, полоски и обводка
  const papers = Array.from({length:N}, (_, i) => {
    const card = CARDS[i % CARDS.length];
    const parts = [0,1].map(() => {
      const el = document.createElementNS(NS, 'g');
      const base = document.createElementNS(NS, 'path');
      base.setAttribute('stroke', 'none'); base.setAttribute('class', 'cardBase');
      const img = document.createElementNS(NS, 'g');
      const strips = Array.from({length:NS_STRIPS}, (_, k) => {
        const im = document.createElementNS(NS, 'image');
        im.setAttribute('href', card);
        im.setAttribute('width', IW); im.setAttribute('height', IH);
        im.setAttribute('preserveAspectRatio', 'none');
        im.setAttribute('clip-path', `url(#strip${k})`);
        img.appendChild(im);
        return im;
      });
      const line = document.createElementNS(NS, 'path');
      line.setAttribute('class', 'cardLine');
      el.append(base, img, line);
      return { el, base, line, strips, depth:0, front:false, on:false };
    });
    return { i, th: i * 2*Math.PI/N, parts, sx:0, sy:0 };
  });
  PAPERS_READY = true;
  const shadowEls = papers.map(() => { const e = document.createElementNS(NS,'path'); $('shadows').appendChild(e); return e; });

  // точка на внутренней/наружной стороне листа: u 0..1 по ширине (слева направо для зрителя), v 0..1 сверху вниз
  function onCard(p, u, v, yb){
    const yt = yb + PH*(1-BELOW), ybt = yb - PH*BELOW;
    const a = p.th + SPAN/2 - u*SPAN;
    return proj(R*Math.cos(a), yt + (ybt-yt)*v, R*Math.sin(a));
  }

  function drawPiece(part, a0, a1, yb, pa0){
    const yt = yb + PH*(1-BELOW), ybt = yb - PH*BELOW;
    const steps = Math.max(2, Math.ceil(Math.abs(a1-a0) / 0.03));
    const top = arc(a0, a1, yt, steps);
    const bot = arc(a0, a1, ybt, steps).reverse();
    const d = pathOf(top.concat(bot), true);
    part.base.setAttribute('d', d);
    part.line.setAttribute('d', d);
    const m = (a0 + a1)/2;
    part.depth = proj(R*Math.cos(m), yb, R*Math.sin(m))[2];
    part.front = isFront(m);
    part.on = true;

    // картинка видна только на внутренней стороне листа (задняя дуга)
    const step = SPAN / NS_STRIPS;
    part.strips.forEach((im, k) => {
      // карточка смотрит внутрь кольца, на кота: картинка на внутренней стороне листа.
      // Изнутри левый край карточки — со стороны большего угла, поэтому идём от pa0+SPAN назад.
      // вертикально: полоска k — k-я колонка слева; горизонтально (поворот по часовой): k-я строка — колонка справа
      const col = LAND ? NS_STRIPS - 1 - k : k;
      const OUTER = part.front;
      const s0 = OUTER ? pa0 + col*step : pa0 + SPAN - col*step, s1 = OUTER ? s0 + step : s0 - step, sm = (s0 + s1)/2;
      if (sm < a0 || sm > a1){ im.style.display = 'none'; return; }
      im.style.display = '';
      const P00 = proj(R*Math.cos(s0), yt, R*Math.sin(s0));
      const P10 = proj(R*Math.cos(s1), yt, R*Math.sin(s1));
      const P01 = proj(R*Math.cos(s0), ybt, R*Math.sin(s0));
      const Ax = P10[0]-P00[0], Ay = P10[1]-P00[1], Bx = P01[0]-P00[0], By = P01[1]-P00[1];
      let m;
      if (!LAND){
        const w = IW / NS_STRIPS, x0 = k*w;
        const a = Ax/w, b = Ay/w, c = Bx/IH, dd = By/IH;
        m = [a, b, c, dd, P00[0]-a*x0, P00[1]-b*x0];
      } else {
        // x картинки идёт вниз по листу, y — справа налево
        const h = IH / NS_STRIPS;
        m = [Bx/IW, By/IW, -Ax/h, -Ay/h, P00[0] + Ax*(k+1), P00[1] + Ay*(k+1)];
      }
      im.setAttribute('transform', `matrix(${m.map((v,i) => v.toFixed(i < 4 ? 4 : 2)).join(' ')})`);
    });
  }

  /* ---------- взгляд ---------- */
  const gaze = { x:0, y:0, tx:0, ty:0, fx:0, fy:0, target:null, next:0 };
  const pointer = { x:0, y:0, until:0 };
  let blinkAt = performance.now() + 2500, blinkT = 0;
  const pointerAbort = new AbortController()
  this.element.addEventListener('pointermove', e => {
    const pt = svg.createSVGPoint(); pt.x = e.clientX; pt.y = e.clientY;
    const q = pt.matrixTransform(svg.getScreenCTM().inverse());
    pointer.x = q.x; pointer.y = q.y; pointer.until = performance.now() + 1400;
  }, { signal: pointerAbort.signal });
  function pickTarget(now){
    const vis = papers.filter(p => p !== gaze.target && !isFront(p.th));
    const pool = vis.length ? vis : papers;
    gaze.target = pool[Math.floor(Math.random()*pool.length)];
    gaze.next = now + 1800 + Math.random()*1600;
  }

  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  let last = performance.now(), t = 0, running = true;
  const SLOT = 2*Math.PI/N;
  let G = 0;

  function frame(now){
    const dt = Math.min(0.05, (now - last)/1000); last = now;
    if (running){
      t += dt;
      const yb = Math.sin(t*0.8) * BOB;

      // кольцо: задняя и передняя дуги
      ringBack.setAttribute('d', pathOf(arc(SIL2, SIL1 + 2*Math.PI, yb, 120)));
      ringFront.setAttribute('d', pathOf(arc(SIL1, SIL2, yb, 80)));

      // вращение
      G += SPEED * dt;
      // листы
      const pieces = [];
      for (const p of papers){
        p.th = p.i*SLOT + Math.PI/2 + G;
        const a0 = p.th - SPAN/2, a1 = p.th + SPAN/2;
        // ищем силуэт внутри листа
        let cut = null;
        for (const s of [SIL1, SIL2]){
          for (const k of [-2,-1,0,1]){
            const c = s + k*2*Math.PI;
            if (c > a0 && c < a1) cut = c;
          }
        }
        p.parts.forEach(pt => pt.on = false);
        if (cut === null) drawPiece(p.parts[0], a0, a1, yb, a0);
        else { drawPiece(p.parts[0], a0, cut, yb, a0); drawPiece(p.parts[1], cut, a1, yb, a0); }
        p.parts.forEach(pt => { pt.el.style.display = pt.on ? '' : 'none'; if (pt.on) pieces.push(pt); });
        const c = proj(R*Math.cos(p.th), yb + PH*0.2, R*Math.sin(p.th));
        p.sx = c[0]; p.sy = c[1];
      }
      // дальние куски раньше ближних
      pieces.sort((a,b) => b.depth - a.depth);
      for (const pc of pieces) (pc.front ? front : back).appendChild(pc.el);

      // «Сцена»: пол и плоские тени листов
        const fy = yb - PH*BELOW;
        // пол чуть шире кольца
        const fl = []; for (let i=0;i<=120;i++){ const a = i/120*2*Math.PI; fl.push(proj(R*1.25*Math.cos(a), fy, R*1.25*Math.sin(a))); }
        $('floor').setAttribute('d', pathOf(fl, true));
        drawPie(fy);
      // взгляд кота
      if (now > pointer.until){
        if (!gaze.target || now > gaze.next || isFront(gaze.target.th)) pickTarget(now);
        gaze.tx = (gaze.target.sx - V.cx) / (V.half*0.8);
        gaze.ty = (gaze.target.sy - V.cy + 120) / 400;
      } else {
        gaze.tx = (pointer.x - V.cx) / 500; gaze.ty = (pointer.y - V.cy + 120) / 300;
      }
      gaze.tx = clamp(gaze.tx, -1, 1); gaze.ty = clamp(gaze.ty, -1, 1);
      gaze.x += (gaze.tx - gaze.x) * Math.min(1, dt*10);
      gaze.y += (gaze.ty - gaze.y) * Math.min(1, dt*10);
      gaze.fx += (gaze.tx - gaze.fx) * Math.min(1, dt*2);
      gaze.fy += (gaze.ty - gaze.fy) * Math.min(1, dt*2);
      const reading = Math.max(0, Math.sin(t*1.2));
      const read = now < pointer.until ? 0 : Math.sin(t*6) * 0.5 * reading;
      // кивок при штампе
      const nod = 0;

      if (now > blinkAt){ blinkT += dt; if (blinkT > .16){ blinkT = 0; blinkAt = now + 2500 + Math.random()*3500; } }
      const sy = blinkT ? Math.max(0.08, Math.abs(Math.cos(blinkT/.16*Math.PI))) : 1;

      const px = gaze.x*3.2 + read, py = gaze.y*2;
      pupilL.setAttribute('transform', `translate(${px.toFixed(2)} ${py.toFixed(2)}) translate(36 36.2) scale(1 ${sy.toFixed(2)}) translate(-36 -36.2)`);
      pupilR.setAttribute('transform', `translate(${px.toFixed(2)} ${py.toFixed(2)}) translate(53.5 35.2) scale(1 ${sy.toFixed(2)}) translate(-53.5 -35.2)`);
      face.setAttribute('transform', `translate(${(gaze.fx*1.6).toFixed(2)} ${(gaze.fy*0.8 + nod).toFixed(2)})`);
      nose.setAttribute('transform', `translate(${(gaze.fx*0.8).toFixed(2)} ${(gaze.fy*0.4).toFixed(2)})`);
    }
    if (!reduce) animation = requestAnimationFrame(frame);
  }
  function clamp(v,a,b){ return Math.max(a, Math.min(b, v)); }
    fit()
    const observer = new IntersectionObserver(([entry]) => { running = entry.isIntersecting })
    observer.observe(this.element)
    const resize = () => {
      fit()
      if (reduce) frame(performance.now())
    }
    window.addEventListener("resize", resize)
    if (reduce) { t = 2; frame(performance.now()) }
    else animation = requestAnimationFrame(frame)
    this.cleanup = () => {
      cancelAnimationFrame(animation)
      observer.disconnect()
      pointerAbort.abort()
      window.removeEventListener("resize", resize)
      this.element.innerHTML = original
    }
  }

  disconnect() { this.cleanup?.() }
}
