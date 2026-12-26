// Symboles des tuiles, viewBox 200x240, centre (100,120).
const rg = (id, stops, x = 35, y = 28, r = 75) =>
  `<radialGradient id="${id}" cx="${x}%" cy="${y}%" r="${r}%">${stops.map(([o, c]) => `<stop offset="${o}" stop-color="${c}"/>`).join('')}</radialGradient>`;
const lg = (id, stops, x2 = 0, y2 = 1) =>
  `<linearGradient id="${id}" x1="0" y1="0" x2="${x2}" y2="${y2}">${stops.map(([o, c]) => `<stop offset="${o}" stop-color="${c}"/>`).join('')}</linearGradient>`;
const range = (n) => [...Array(n).keys()];
const LEAF = lg('leaf', [[0, '#7ED957'], [.5, '#2E9E3F'], [1, '#0E5F2B']], 1, 1);
const leaf = (x, y, rot, s = 1) =>
  `<g transform="translate(${x} ${y}) rotate(${rot}) scale(${s})"><path d="M0 0 C14 -26 46 -32 76 -12 C56 14 22 20 0 0Z" fill="url(#leaf)"/><path d="M2 -1 Q36 -12 70 -11" stroke="#D3F5A8" stroke-width="2.4" fill="none" opacity=".75"/></g>`;
const shine = (cx, cy, rx, ry, rot = -25, o = .6) =>
  `<ellipse cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry}" fill="#fff" opacity="${o}" transform="rotate(${rot} ${cx} ${cy})" filter="url(#b3)"/>`;

const S = {};

S.mangue = LEAF + rg('a', [[0, '#FFE873'], [.35, '#FFB21E'], [.7, '#F2622B'], [1, '#B8231F']]) +
  `<path d="M112 62 C166 64 184 118 166 164 C148 208 86 222 48 190 C14 160 22 108 58 80 C76 66 94 61 112 62Z" fill="url(#a)"/>` +
  `<path d="M112 64 C110 50 106 42 100 32" stroke="#6B3E14" stroke-width="8" fill="none" stroke-linecap="round"/>` + leaf(108, 50, -8, 1) + shine(70, 116, 13, 30, 32);

S.ananas = LEAF + rg('a', [[0, '#FFF08A'], [.45, '#FBB917'], [1, '#C25E05']]) +
  `<clipPath id="c"><ellipse cx="100" cy="152" rx="54" ry="68"/></clipPath>` +
  [[-52, 1], [52, 1], [-30, 1.12], [30, 1.12], [-12, 1.2], [12, 1.2]].map(([r, s]) =>
    `<path transform="translate(100 96) rotate(${r}) scale(${s})" d="M-11 0 C-15 -30 -8 -52 0 -72 C8 -52 15 -30 11 0Z" fill="url(#leaf)" stroke="#0B5226" stroke-width="1.5"/>`).join('') +
  `<ellipse cx="100" cy="152" rx="54" ry="68" fill="url(#a)"/><g clip-path="url(#c)" stroke="#A04E05" stroke-width="3.6" opacity=".8">` +
  range(12).map(i => `<path d="M${-60 + i * 26} 70 l170 170 M${260 - i * 26} 70 l-170 170"/>`).join('') + `</g><g clip-path="url(#c)" fill="#FFF3A6" opacity=".8">` +
  range(7).flatMap(r => range(6).map(k => `<circle cx="${35 + k * 26 + (r % 2) * 13}" cy="${88 + r * 26 / 2 * 1.0 * 2}" r="3"/>`)).join('') + `</g>` + shine(74, 124, 9, 26, 18, .5);

S.cola = LEAF + rg('a', [[0, '#FF9C86'], [.45, '#D03A35'], [1, '#6E1118']]) + rg('b', [[0, '#FFF3E0'], [.5, '#F3C6A6'], [1, '#B9705A']]) +
  leaf(100, 58, -32, 1) + leaf(98, 58, 205, .85) +
  `<path d="M94 58 C46 62 20 112 34 164 C44 202 74 216 96 204 C84 160 84 106 94 58Z" fill="url(#a)"/><path d="M104 58 C154 60 182 108 168 162 C158 200 128 216 106 204 C116 160 116 108 104 58Z" fill="url(#b)"/>` +
  `<path d="M140 88 C152 116 152 146 138 178" stroke="#A85A48" stroke-width="4" fill="none" opacity=".6" stroke-linecap="round"/>` + shine(56, 118, 9, 28, 14, .55) + shine(130, 100, 7, 18, -14, .7);

S.cacao = LEAF + rg('a', [[0, '#FFC56B'], [.4, '#E2701D'], [1, '#7C2A0B']], 30, 30, 80) + rg('w', [[0, '#FFFFFF'], [.7, '#F8E9D2'], [1, '#D2AE86']]) +
  `<g transform="rotate(18 100 120)"><path d="M100 22 C152 40 168 98 156 150 C148 190 122 214 100 222 C78 214 52 190 44 150 C32 98 48 40 100 22Z" fill="url(#a)"/>` +
  `<path d="M100 46 C132 62 140 106 134 146 C128 176 114 192 100 200 C86 192 72 176 66 146 C60 106 68 62 100 46Z" fill="#5A2410"/>` +
  range(5).map(r => [-1, 1].map(s => `<ellipse cx="${100 + s * (r === 0 || r === 4 ? 11 : 16)}" cy="${72 + r * 27}" rx="${r === 0 || r === 4 ? 11 : 15}" ry="13" fill="url(#w)" stroke="#A9835E" stroke-width="1.5"/>`).join('')).join('') +
  `<path d="M56 74 C48 110 50 142 62 172" stroke="#FFE0A0" stroke-width="5" fill="none" opacity=".7" stroke-linecap="round" filter="url(#b1)"/><path d="M100 24 V8" stroke="#6B3E14" stroke-width="10" stroke-linecap="round"/></g>`;

S.alloco = rg('a', [[0, '#FFE98A'], [.5, '#F7AE1C'], [1, '#B25A06']]) + rg('p', [[0, '#FFFFFF'], [.7, '#E8F0F5'], [1, '#A9BCC8']], 50, 40, 60) +
  `<ellipse cx="100" cy="150" rx="88" ry="60" fill="#8DA2B0"/><ellipse cx="100" cy="144" rx="88" ry="60" fill="url(#p)"/><ellipse cx="100" cy="142" rx="70" ry="45" fill="#D6E2EA"/>` +
  [[62, 142, -20], [136, 146, 22], [100, 162, 4], [78, 116, 18], [122, 114, -16], [100, 132, 6], [96, 92, -10]].map(([x, y, r]) =>
    `<g transform="translate(${x} ${y}) rotate(${r})"><ellipse cy="5" rx="31" ry="20" fill="#7A3A05"/><ellipse rx="31" ry="20" fill="url(#a)" stroke="#9A4B06" stroke-width="2.5"/><path d="M-13 0 H13 M-7 -5 L7 5 M7 -5 L-7 5" stroke="#A85D0C" stroke-width="2.6" stroke-linecap="round" opacity=".75"/><ellipse cx="-10" cy="-8" rx="9" ry="4" fill="#fff" opacity=".55"/></g>`).join('') +
  `<path d="M34 160 C24 146 26 132 38 122 C38 140 46 150 60 158Z" fill="#D9261C"/><path d="M38 122 q-2 -8 4 -12" stroke="#2E7D32" stroke-width="5" fill="none" stroke-linecap="round"/>`;

S.elephant = rg('a', [[0, '#D3DCE6'], [.5, '#8E9DAF'], [1, '#465466']]) + rg('b', [[0, '#C6D0DC'], [.6, '#7C8B9E'], [1, '#3F4C5C']]) + lg('t', [[0, '#FFFFFF'], [1, '#D9C79C']]) +
  [1, -1].map(s => `<g transform="translate(100 0) scale(${s} 1)"><path d="M26 66 C58 22 104 46 96 104 C92 146 62 170 34 146Z" fill="url(#b)"/><path d="M36 78 C58 52 82 66 78 104 C76 130 58 146 38 132Z" fill="#E2A7A2" opacity=".75"/></g>`).join('') +
  `<path d="M100 40 C146 40 158 84 148 118 C142 142 126 150 122 172 C118 200 128 214 112 220 C92 226 78 208 78 176 C76 152 58 142 52 118 C42 84 54 40 100 40Z" fill="url(#a)"/>` +
  `<path d="M70 146 C62 166 54 176 38 178 C50 190 76 182 84 158Z M130 146 C138 166 146 176 162 178 C150 190 124 182 116 158Z" fill="url(#t)" stroke="#9A8354" stroke-width="1.5"/>` +
  range(5).map(i => `<path d="M${82 + i} ${156 + i * 12} q18 8 36 0" stroke="#465466" stroke-width="2.4" fill="none" opacity=".55"/>`).join('') +
  [74, 126].map(x => `<circle cx="${x}" cy="104" r="8" fill="#16202B"/><circle cx="${x - 2.5}" cy="101" r="2.8" fill="#fff"/>`).join('') +
  `<path d="M100 48 l16 20 -16 20 -16 -20z" fill="#F77F00" stroke="#FFE3A3" stroke-width="3"/><circle cx="100" cy="68" r="5" fill="#fff"/>` + shine(76, 66, 8, 14, 30, .5);

S.banane = lg('a', [[0, '#FFF18A'], [.5, '#FFCB1F'], [1, '#C97A06']], 1, 1) + '<g transform="translate(5 16) scale(.88)">' +
  [[-36, 0, .98], [-14, 2, 1], [10, 0, 1.02], [36, -4, 1]].map(([r, dx, s]) =>
    `<g transform="translate(${104 + dx} 44) rotate(${r}) scale(${s})"><path d="M-10 0 C-30 50 -28 112 2 166 C6 172 14 170 14 162 C26 116 26 54 12 0Z" fill="url(#a)" stroke="#9C5F06" stroke-width="2.5"/><path d="M-4 14 C-14 66 -8 116 8 158" stroke="#B9760A" stroke-width="3" fill="none" opacity=".65"/><path d="M0 164 q8 10 14 0 l-2 -8 h-10z" fill="#4A2C0C"/></g>`).join('') +
  `<path d="M82 52 C84 32 92 20 98 10 L116 14 C114 28 122 40 128 54 C112 62 96 62 82 52Z" fill="#7C9A2A" stroke="#4C6414" stroke-width="2.5"/></g>`;

S.coco = rg('a', [[0, '#B77B45'], [.5, '#7A4520'], [1, '#331707']]) + rg('w', [[0, '#FFFFFF'], [.75, '#F6F3EA'], [1, '#CFC8B4']], 45, 40, 60) + rg('i', [[0, '#FFFFFF'], [1, '#CBDDE0']], 60, 70, 70) +
  `<circle cx="76" cy="92" r="60" fill="url(#a)"/>` + range(16).map(i => `<path d="M${30 + i * 6} ${50 + (i % 4) * 10} q8 24 0 50" stroke="#D39A5F" stroke-width="1.8" fill="none" opacity=".4"/>`).join('') +
  [[58, 62], [78, 54], [74, 76]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="6.5" fill="#1F0D03"/>`).join('') +
  `<g transform="rotate(-14 118 156)"><path d="M46 150 A72 66 0 0 0 190 150Z" fill="url(#a)"/><ellipse cx="118" cy="150" rx="72" ry="42" fill="#5B3013"/><ellipse cx="118" cy="150" rx="65" ry="36" fill="url(#w)"/><ellipse cx="118" cy="155" rx="44" ry="22" fill="url(#i)" stroke="#B9C9C9" stroke-width="2"/></g>`;

S.djembe = lg('a', [[0, '#7A3A12'], [.3, '#D98A3D'], [.6, '#A85A1E'], [1, '#4B210A']], 1, 0) + rg('s', [[0, '#FFFBEF'], [.7, '#EFD9AC'], [1, '#B98C4E']], 45, 40, 60) +
  `<path d="M34 56 C36 110 66 128 76 146 C80 168 66 196 58 214 Q100 230 142 214 C134 196 120 168 124 146 C134 128 164 110 166 56Z" fill="url(#a)"/>` +
  `<path d="M68 192 Q100 204 132 192" stroke="#F77F00" stroke-width="9" fill="none"/><path d="M76 160 Q100 168 124 160" stroke="#0E8F55" stroke-width="7" fill="none"/>` +
  `<path d="M36 72 L58 116 L76 78 L100 128 L124 78 L142 116 L164 72" stroke="#FFF2D0" stroke-width="4.5" fill="none" stroke-linejoin="round"/>` +
  `<ellipse cx="100" cy="56" rx="70" ry="28" fill="#8C1D18"/><ellipse cx="100" cy="50" rx="68" ry="26" fill="url(#s)" stroke="#6B2E0E" stroke-width="3"/><ellipse cx="94" cy="48" rx="34" ry="11" fill="#C99C5E" opacity=".35"/>`;

S.or = rg('a', [[0, '#FFFBD0'], [.35, '#FFD34A'], [.75, '#D08A0E'], [1, '#7C4603']]) + rg('b', [[0, '#C98309'], [1, '#FFE07A']], 40, 35, 70) +
  `<circle cx="100" cy="120" r="84" fill="url(#a)" stroke="#8A5206" stroke-width="3"/>` +
  range(24).map(i => `<circle cx="100" cy="46" r="6" fill="#FFF1A8" stroke="#A86707" stroke-width="1.6" transform="rotate(${i * 15} 100 120)"/>`).join('') +
  `<circle cx="100" cy="120" r="62" fill="url(#b)" stroke="#8A5206" stroke-width="2.5"/>` +
  range(8).map(i => `<path d="M100 114 C88 96 90 78 100 64 C110 78 112 96 100 114Z" fill="url(#a)" stroke="#8A5206" stroke-width="2.2" transform="rotate(${i * 45} 100 120)"/>`).join('') +
  `<circle cx="100" cy="120" r="17" fill="#C2261D" stroke="#FFE07A" stroke-width="4"/>` + shine(94, 113, 5, 4, 0, .9);

S.hibiscus = LEAF + rg('a', [[0, '#8E0B2B'], [.3, '#E11D48'], [.75, '#FF5C7A'], [1, '#FFA9B8']], 50, 100, 105) +
  leaf(120, 176, 30, 1) + leaf(82, 180, 150, 1) +
  range(5).map(i => `<g transform="rotate(${i * 72} 100 116)"><path d="M100 116 C58 100 46 50 76 30 C88 22 96 30 100 34 C104 30 112 22 124 30 C154 50 142 100 100 116Z" fill="url(#a)" stroke="#A3123A" stroke-width="2"/><path d="M100 108 V52 M94 104 C82 84 78 70 80 54 M106 104 C118 84 122 70 120 54" stroke="#B30E3A" stroke-width="2" fill="none" opacity=".55"/></g>`).join('') +
  `<path d="M100 116 C112 96 124 84 146 72" stroke="#FFD65A" stroke-width="7" fill="none" stroke-linecap="round"/>` + [[146, 72], [138, 68], [142, 82], [132, 76], [152, 80], [150, 64]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="5" fill="#FFE98A" stroke="#D08A0E"/>`).join('');

S.cafe = LEAF + rg('a', [[0, '#C98A5A'], [.45, '#7B4422'], [1, '#2C1206']]) + rg('r', [[0, '#FF9B85'], [.45, '#D8281F'], [1, '#6E0B10']]) +
  leaf(96, 64, -28, 1.1) + leaf(94, 66, 208, 1.05) + [[84, 74], [116, 78]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="21" fill="url(#r)"/><circle cx="${x - 7}" cy="${y - 8}" r="5" fill="#fff" opacity=".7"/>`).join('') +
  [[58, 146, -28], [140, 144, 26], [100, 186, 82]].map(([x, y, r]) =>
    `<g transform="translate(${x} ${y}) rotate(${r})"><ellipse rx="30" ry="43" fill="url(#a)"/><path d="M4 -41 C-14 -16 16 12 -3 41" stroke="#1E0B03" stroke-width="6" fill="none"/><path d="M8 -38 C-8 -14 20 12 2 39" stroke="#D9A272" stroke-width="2" fill="none" opacity=".7"/></g>`).join('');

S.poisson = lg('a', [[0, '#1D6FA5'], [.45, '#5CC2E0'], [.75, '#E9FAFF'], [1, '#F7C98B']]) + lg('f', [[0, '#FFB347'], [1, '#D9531E']]) +
  `<g transform="translate(4 12) scale(.93) rotate(-24 100 120)"><path d="M150 120 C172 92 188 84 200 78 C192 106 192 134 200 162 C188 156 172 148 150 120Z" fill="url(#f)" stroke="#A33C10" stroke-width="2"/><path d="M66 78 C88 44 124 48 134 86Z M84 158 C96 188 116 186 122 156Z" fill="url(#f)" stroke="#A33C10" stroke-width="2"/>` +
  `<path d="M2 122 C30 70 104 62 162 120 C104 178 30 172 2 122Z" fill="url(#a)" stroke="#155378" stroke-width="2.5"/>` +
  range(4).flatMap(c => range(4).map(r => `<path d="M${70 + c * 20} ${92 + r * 15} q10 7 0 15" stroke="#155378" stroke-width="2.2" fill="none" opacity=".5"/>`)).join('') +
  `<path d="M52 88 C64 108 64 136 52 156" stroke="#155378" stroke-width="3.5" fill="none"/><circle cx="32" cy="110" r="10" fill="#fff" stroke="#155378" stroke-width="2"/><circle cx="31" cy="110" r="5.5" fill="#111"/><path d="M4 126 q12 8 22 4" stroke="#155378" stroke-width="3" fill="none"/></g>`;

S.palmier = LEAF + lg('a', [[0, '#6B3E14'], [.5, '#C58A4B'], [1, '#5A300E']], 1, 0) + lg('g', [[0, '#FFE08A'], [1, '#E09A2B']]) +
  `<ellipse cx="100" cy="206" rx="74" ry="18" fill="url(#g)"/><path d="M92 206 C96 160 92 120 104 78 L118 80 C108 122 114 162 118 206Z" fill="url(#a)"/>` +
  range(8).map(i => `<path d="M94 ${194 - i * 14} q12 6 22 0" stroke="#4A260A" stroke-width="2.6" fill="none" opacity=".6"/>`).join('') +
  [[200, 1.15], [168, 1.05], [232, 1.1], [270, .8], [308, 1.1], [342, 1.15], [14, 1.05]].map(([r, s]) =>
    `<g transform="translate(110 76) rotate(${r}) scale(${s})"><path d="M0 0 C24 -26 58 -20 80 14 C68 8 62 10 58 16 C54 6 46 4 42 10 C38 2 30 2 26 8 C20 2 8 4 0 0Z" fill="url(#leaf)" stroke="#0B5226" stroke-width="1.6"/></g>`).join('') +
  [[100, 84], [116, 88], [108, 96]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="9" fill="#8A4A1C" stroke="#4A260A" stroke-width="1.5"/>`).join('');

S.pagne = lg('a', [[0, '#1F5FBF'], [1, '#0B2B66']], 1, 1) +
  `<clipPath id="c"><path d="M26 34 Q100 22 174 34 V206 Q100 194 26 206Z"/></clipPath><g clip-path="url(#c)"><rect width="200" height="240" fill="url(#a)"/>` +
  range(5).map(i => `<rect x="${26 + i * 32}" y="0" width="7" height="240" fill="${i % 2 ? '#FFFFFF' : '#FFC93C'}" opacity=".9"/>`).join('') +
  range(3).map(r => `<g transform="translate(100 ${64 + r * 56})"><path d="M-66 0 L-33 -24 L0 0 L-33 24Z M0 0 L33 -24 L66 0 L33 24Z" fill="#F77F00" stroke="#FFF1C9" stroke-width="4"/><path d="M-46 0 L-33 -10 L-20 0 L-33 10Z M20 0 L33 -10 L46 0 L33 10Z" fill="#0E8F55"/></g>`).join('') +
  range(60).map(i => `<path d="M0 ${i * 4} H200" stroke="#000" stroke-width="1" opacity=".13"/>`).join('') +
  `<path d="M60 0 V240 M132 0 V240" stroke="#000" stroke-width="16" opacity=".12" filter="url(#b3)"/><path d="M84 0 V240 M156 0 V240" stroke="#fff" stroke-width="12" opacity=".16" filter="url(#b3)"/></g>` +
  range(13).map(i => `<path d="M${32 + i * 11.4} 202 v16" stroke="#FFC93C" stroke-width="4" stroke-linecap="round"/>`).join('');

S.piment = LEAF + lg('a', [[0, '#FF8A5C'], [.4, '#E3241B'], [1, '#7E0A0E']], 1, 1) + lg('b', [[0, '#FFE98A'], [.4, '#F9A61A'], [1, '#B85A05']], 1, 1) +
  `<path d="M118 66 C168 74 176 130 146 172 C132 192 118 204 104 212 C120 176 122 146 108 112 C100 92 102 70 118 66Z" fill="url(#b)" stroke="#9A4B06" stroke-width="2"/>` +
  `<path d="M58 62 C100 58 112 104 92 150 C78 182 54 204 24 214 C46 180 48 150 40 118 C34 90 38 68 58 62Z" fill="url(#a)" stroke="#6E0B10" stroke-width="2"/>` +
  `<path d="M38 70 C50 52 72 52 82 70 C68 66 52 66 38 70Z M98 76 C110 58 132 58 142 78 C128 70 112 70 98 76Z" fill="url(#leaf)" stroke="#0B5226" stroke-width="2"/><path d="M60 58 C62 40 72 32 86 26 M120 62 C118 46 108 34 86 26" stroke="#2E7D32" stroke-width="7" fill="none" stroke-linecap="round"/>` + leaf(88, 28, 4, .9) + shine(60, 108, 7, 26, -6, .6) + shine(130, 108, 6, 22, -10, .6);

const ORDER = ['mangue', 'elephant', 'cacao', 'ananas', 'djembe', 'cola', 'hibiscus', 'banane', 'poisson', 'or', 'coco', 'pagne', 'cafe', 'palmier', 'alloco', 'piment'];
module.exports = { S, ORDER, lg, rg, range };
