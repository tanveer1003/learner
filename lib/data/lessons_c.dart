import '../core/theme.dart';
import 'models.dart';

const _pass = CheckState.pass;
const _fail = CheckState.fail;
const _wait = CheckState.wait;

List<CheckItem> _pipe(List<String> labels, List<CheckState> states) => [
  for (var i = 0; i < labels.length; i++) CheckItem(labels[i], states[i]),
];

// ───────────────── Lesson 6 · Which order block is price respecting? ─────────────────
Lesson whichOb() {
  final b = buildLegs(40, [
    [34, 4], // idx 3  OB1 (last down candle before the first impulse)
    [52, 5], // idx 8  impulse
    [45, 4], // idx 12 OB2 (last down candle before the second impulse)
    [66, 5], // idx 17 impulse, new high
    [56, 3], // idx 20 OB3 (pullback candle, but only a weak bounce follows)
    [62, 2], // idx 22 weak bounce, no BOS
    [46.5, 6], // idx 28 sell-off: closes through OB3, taps OB2
    [75, 8], // idx 36 rally
  ], amp: 1.2);
  return Lesson(
    id: 'which-ob',
    title: 'Which OB is Respected?',
    hook: 'Three order blocks, one trade: pick the block price truly honors.',
    emoji: '06',
    accent: C.violet,
    candles: b.candles,
    steps: [
      LessonStep(
        title: 'Mark every candidate',
        sub: 'OB1, OB2, OB3',
        caption: 'Charts often show several order blocks. Mark each one, then test them. Only one will be the block price respects.',
        visible: 21,
        overlays: [
          Ann.zone(
            3,
            38,
            37.1,
            33.3,
            C.violet,
            text: 'OB1',
            id: 'ob1',
            start: .1,
            end: .4,
          ),
          Ann.zone(
            12,
            38,
            48.6,
            43.8,
            C.violet,
            text: 'OB2',
            id: 'ob2',
            start: .3,
            end: .6,
          ),
          Ann.zone(
            20,
            38,
            61.1,
            55.3,
            C.violet,
            text: 'OB3',
            id: 'ob3',
            start: .5,
            end: .8,
          ),
        ],
        checks: _pipe(
          ['OB1 candidate', 'OB2 candidate', 'OB3 candidate'],
          [_wait, _wait, _wait],
        ),
      ),
      LessonStep(
        title: 'Test 1: displacement',
        sub: 'Did it launch a real move?',
        caption: 'A valid order block is followed by a strong impulse that breaks structure. OB1 and OB2 did. OB3 only produced a weak bounce, so it fails the first test.',
        visible: 23,
        overlays: [
          Ann.tag(7, 60, 'BOS', C.green, temp: true, start: .1, end: .3),
          Ann.tag(16, 74, 'BOS', C.green, temp: true, start: .25, end: .45),
          Ann.tag(22, 71, 'NO BOS', C.red, temp: true, start: .45, end: .65),
          Ann.zone(
            20,
            38,
            61.1,
            55.3,
            C.red,
            text: 'OB3: WEAK',
            id: 'ob3',
            dim: .5,
            grow: false,
            start: .6,
            end: .9,
          ),
        ],
        checks: _pipe(
          ['OB1 displacement', 'OB2 displacement', 'OB3 displacement'],
          [_pass, _pass, _fail],
        ),
      ),
      LessonStep(
        title: 'Test 2: location',
        sub: 'Discount for buys',
        caption: 'Draw the 50 percent level of the range. For buys we want blocks in discount. OB1 and OB2 sit below it. OB3 is in premium, a second strike against it.',
        visible: 23,
        overlays: [
          Ann.hline(3, 38, 50.2, C.amber, text: 'EQ 50%', start: .1, end: .5),
          Ann.tag(33, 43, 'DISCOUNT', C.green, temp: true, start: .4, end: .6),
          Ann.tag(33, 58, 'PREMIUM', C.red, temp: true, start: .5, end: .7),
        ],
        checks: _pipe(
          ['OB1 discount', 'OB2 discount', 'OB3 premium'],
          [_pass, _pass, _fail],
        ),
      ),
      LessonStep(
        title: 'Test 3: body closes',
        sub: 'Broken = invalid',
        caption: 'Price sells off and a candle body closes below OB3. A close through a block breaks it. OB3 is now invalid and we ignore it.',
        visible: 26,
        overlays: [
          Ann.ring(25, 54.1, C.red, start: .4, end: .6),
          Ann.tag(
            26,
            67,
            'CLOSED THROUGH',
            C.red,
            temp: true,
            start: .55,
            end: .8,
          ),
          Ann.zone(
            20,
            38,
            61.1,
            55.3,
            C.red,
            text: 'OB3: BROKEN',
            id: 'ob3',
            dim: .4,
            grow: false,
            start: .6,
            end: .95,
          ),
        ],
        checks: _pipe(
          ['OB1 untouched', 'OB2 untouched', 'OB3 broken'],
          [_wait, _wait, _fail],
        ),
      ),
      LessonStep(
        title: 'Price taps OB2',
        sub: 'Wick in, close holds',
        caption: 'Now price drops into OB2. It wicks inside the zone, but the candle closes back above the low. OB2 holds. This is the order block price is respecting.',
        visible: 29,
        overlays: [
          Ann.ring(28, 46.5, C.green, start: .3, end: .5),
          Ann.tag(28, 58, 'HOLDS', C.green, temp: true, start: .45, end: .7),
          Ann.zone(
            12,
            38,
            48.6,
            43.8,
            C.green,
            text: 'OB2: RESPECTED',
            id: 'ob2',
            glow: true,
            grow: false,
            start: .5,
            end: .9,
          ),
        ],
        checks: _pipe(
          ['OB2 respected', 'OB3 broken', 'OB1 not reached'],
          [_pass, _fail, _wait],
        ),
      ),
      LessonStep(
        title: 'The reaction',
        sub: 'Respect pays',
        caption: 'Price rallies from OB2 and breaks the previous high. We never needed OB1, and OB3 would have stopped us out. Always trade the block that is respected.',
        visible: 37,
        overlays: [
          Ann.hline(17, 38, 67.1, C.cyan, text: 'BOS', start: .45, end: .8),
          Ann.arrow(29, 48, 35, 74, C.green, start: .1, end: .7),
          Ann.zone(
            3,
            38,
            37.1,
            33.3,
            C.violet,
            text: 'OB1: NOT NEEDED',
            id: 'ob1',
            dim: .45,
            grow: false,
            start: .3,
            end: .7,
          ),
        ],
        checks: _pipe(
          ['OB2 respected', 'New high made', 'OB1 not needed'],
          [_pass, _pass, _pass],
        ),
      ),
    ],
    keyPoints: const [
      'List every OB, then eliminate: no displacement, wrong side of 50 percent, or a body close through it.',
      'Respected = price wicks into the block and the candle body closes back out of it.',
      'Broken = a candle body closes through the block. Ignore it from then on.',
      'Prefer the nearest unmitigated block in discount (buys) or premium (sells).',
    ],
    quiz: const QuizQ(
      'A candle body closes through an order block. What does that mean?',
      [
        'The block is respected',
        'The block is broken, find the next untouched block',
        'You should double your size',
        'Move your stop further away',
      ],
      1,
      'A close through the body breaks the block. It stops being a valid entry zone.',
    ),
  );
}

// ───────────────── Lesson 7 · Strategy: Sweep + CHoCH + OB (short) ─────────────────
Lesson sweepChochOb() {
  final head = buildLegs(52, [
    [44, 3], // idx 2  swing low = sell-side liquidity target
    [66, 5], // idx 7  first high
    [58, 3], // idx 10
    [66.5, 4], // idx 14 equal high
    [60, 3], // idx 17 last higher low
  ], amp: 1.2);
  final tail = buildLegs(52.5, [
    [64.5, 4], // idx 22..25 retest into the bearish OB
    [42, 7], // idx 26..32 drop to the target
  ], amp: 1.2);
  final candles = <Candle>[
    ...head.candles,
    const Candle(
      60,
      71.5,
      59.5,
      63.5,
    ), // 18 sweep: wick above equal highs, closes back inside
    const Candle(63.5, 66.8, 62.6, 65.8), // 19 bearish OB (last up candle)
    const Candle(
      65.8,
      66.2,
      53.5,
      54.0,
    ), // 20 displacement, closes below last HL
    const Candle(54.0, 58.0, 51.5, 52.5), // 21 leaves FVG 58.0 - 62.6
    ...tail.candles,
  ];
  const labels = ['Liquidity', 'Sweep', 'CHoCH', 'OB + FVG', 'OB respected'];
  return Lesson(
    id: 'strat-sweep',
    title: 'Strategy: Sweep + CHoCH + OB',
    hook:
        'A full reversal sell setup, from liquidity grab to the respected OB.',
    emoji: '07',
    accent: C.red,
    candles: candles,
    steps: [
      LessonStep(
        title: 'Find the liquidity',
        sub: 'Equal highs in premium',
        caption: 'Price has made equal highs. Buyers have stops and breakout orders above them. This is the liquidity big players want to take.',
        visible: 18,
        overlays: [
          Ann.hline(
            6,
            26,
            67.6,
            C.amber,
            text: 'equal highs',
            start: .2,
            end: .6,
          ),
          Ann.ring(7, 67.3, C.amber, start: .4, end: .6),
          Ann.ring(14, 67.8, C.amber, start: .55, end: .75),
          Ann.zone(
            6,
            26,
            74,
            68.2,
            C.amber,
            text: 'BUY-SIDE LIQUIDITY',
            start: .5,
            end: .9,
          ),
        ],
        checks: _pipe(labels, [_pass, _wait, _wait, _wait, _wait]),
      ),
      LessonStep(
        title: 'Step 1: the sweep',
        sub: 'Wick above, close inside',
        caption: 'Price spikes above the equal highs and the candle closes back below them. The stops are taken. Buyers are trapped.',
        visible: 19,
        overlays: [
          Ann.ring(18, 71.5, C.red, start: .3, end: .55),
          Ann.tag(18, 77, 'SWEEP', C.red, temp: true, start: .5, end: .8),
        ],
        checks: _pipe(labels, [_pass, _pass, _wait, _wait, _wait]),
      ),
      LessonStep(
        title: 'Step 2: CHoCH',
        sub: 'Structure flips down',
        caption: 'Now a strong sell candle closes below the last higher low. That is a change of character. Without it, never sell a sweep.',
        visible: 22,
        overlays: [
          Ann.hline(17, 35, 58.9, C.red, text: 'last HL', start: .1, end: .4),
          Ann.arrow(19, 66, 21, 52, C.red, start: .2, end: .6),
          Ann.ring(20, 58.9, C.red, start: .5, end: .7),
          Ann.tag(23, 71, 'CHoCH', C.red, start: .65, end: .9),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _wait, _wait]),
      ),
      LessonStep(
        title: 'Step 3: mark OB + FVG',
        sub: 'The last up candle',
        caption: 'Find the last up candle before the drop. That is the bearish order block. The sell candle also left a fair value gap right under it.',
        visible: 22,
        overlays: [
          Ann.candleHL(19, C.violet, temp: true, start: .1, end: .3),
          Ann.zone(
            19,
            35,
            66.8,
            62.6,
            C.violet,
            text: 'BEARISH OB',
            id: 'ob',
            start: .3,
            end: .65,
          ),
          Ann.zone(
            19,
            35,
            62.6,
            58.0,
            C.cyan,
            text: 'FVG',
            id: 'fvg',
            start: .5,
            end: .85,
          ),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _wait]),
      ),
      LessonStep(
        title: 'Step 4: wait for the retest',
        sub: 'Does it respect the OB?',
        caption: 'Price rallies back into the order block. It cannot close above the block and gets rejected. The OB is respected. Now we have our entry.',
        visible: 26,
        overlays: [
          Ann.ring(25, 64.5, C.green, start: .3, end: .5),
          Ann.tag(27, 73, 'REJECTED', C.green, temp: true, start: .4, end: .65),
          Ann.zone(
            19,
            35,
            66.8,
            62.6,
            C.green,
            text: 'OB: RESPECTED',
            id: 'ob',
            glow: true,
            grow: false,
            start: .5,
            end: .9,
          ),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _pass]),
      ),
      LessonStep(
        title: 'The trade plan',
        sub: 'Entry, stop, target',
        caption: 'Sell at the block. Put the stop above the sweep high. Aim for the sell-side liquidity at the old low. Risk is small, reward is nearly three times larger.',
        visible: 33,
        overlays: [
          Ann.hline(
            22,
            35,
            64.5,
            C.cyan,
            text: 'ENTRY 64.5',
            dashed: false,
            start: .1,
            end: .35,
          ),
          Ann.hline(
            22,
            35,
            72,
            C.red,
            text: 'STOP 72',
            dashed: false,
            start: .2,
            end: .45,
          ),
          Ann.hline(
            22,
            35,
            43,
            C.green,
            text: 'TARGET 43',
            dashed: false,
            start: .3,
            end: .55,
          ),
          Ann.arrow(26, 64, 32, 44, C.cyan, start: .45, end: .9),
          Ann.tag(31, 70, 'RR 1:2.9', C.green, start: .8, end: .95),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _pass]),
      ),
    ],
    keyPoints: const [
      'Sequence matters: liquidity, sweep, change of character, then the OB with FVG.',
      'Never enter on the sweep alone. Wait for a CHoCH to confirm the flip.',
      'The entry is only valid if the order block is respected on the retest.',
      'Stop goes beyond the sweep high. Target is the opposite liquidity pool.',
    ],
    quiz: const QuizQ(
      'In the sweep strategy, what must happen before you sell the order block?',
      [
        'Price makes a green candle',
        'A change of character after the sweep',
        'The news is released',
        'Price touches the 200 moving average',
      ],
      1,
      'The CHoCH confirms that structure has flipped. A sweep alone can still continue higher.',
    ),
  );
}

// ───────────────── Lesson 8 · Strategy: Pullback to OB + FVG (long) ─────────────────
Lesson pullbackObFvg() {
  final head = buildLegs(40, [
    [52, 5], // idx 4  swing high 53.3
    [47, 3], // idx 7  pullback
  ], amp: 1.2);
  final tail = buildLegs(63, [
    [70, 3], // idx 11..13 higher high
    [51, 6], // idx 14..19 pullback into FVG
    [84, 8], // idx 20..27 continuation
  ], amp: 1.2);
  final candles = <Candle>[
    ...head.candles,
    const Candle(
      47.0,
      50.0,
      45.8,
      46.6,
    ), // 8  bullish OB (last down candle) = FVG candle 1
    const Candle(46.6, 60.0, 46.2, 59.0), // 9  displacement, breaks 53.3
    const Candle(59.0, 64.0, 54.0, 63.0), // 10 candle 3, FVG 50.0 - 54.0
    ...tail.candles,
  ];
  const labels = ['Bias', 'BOS', 'OB + FVG', 'Discount', 'Respected'];
  return Lesson(
    id: 'strat-pullback',
    title: 'Strategy: Pullback to OB + FVG',
    hook: 'The trend-following buy: let price come back to the zone.',
    emoji: '08',
    accent: C.green,
    candles: candles,
    steps: [
      LessonStep(
        title: 'Step 1: bias',
        sub: 'Trend is up',
        caption: 'Start with direction. Price is making higher highs and higher lows, so we only look for buys. No bias, no trade.',
        visible: 8,
        overlays: [
          Ann.hline(
            4,
            12,
            53.3,
            C.cyan,
            text: 'swing high',
            start: .2,
            end: .6,
          ),
          Ann.ring(4, 53.3, C.cyan, start: .4, end: .6),
          Ann.tag(
            6,
            62,
            'BULLISH BIAS',
            C.green,
            temp: true,
            start: .55,
            end: .85,
          ),
        ],
        checks: _pipe(labels, [_pass, _wait, _wait, _wait, _wait]),
      ),
      LessonStep(
        title: 'Step 2: displacement',
        sub: 'Break of structure',
        caption: 'A big green candle closes above the swing high. That is a break of structure with displacement. Smart money is buying here.',
        visible: 14,
        overlays: [
          Ann.arrow(8, 47, 13, 70, C.green, start: .1, end: .6),
          Ann.ring(9, 53.3, C.green, start: .45, end: .65),
          Ann.tag(11, 78, 'BOS', C.green, temp: true, start: .6, end: .85),
        ],
        checks: _pipe(labels, [_pass, _pass, _wait, _wait, _wait]),
      ),
      LessonStep(
        title: 'Step 3: mark OB + FVG',
        sub: 'Two reasons, one zone',
        caption: 'The last down candle before the impulse is the order block. The impulse also left a fair value gap right above it. Stacked together they make a strong zone.',
        visible: 14,
        overlays: [
          Ann.candleHL(8, C.violet, temp: true, start: .1, end: .3),
          Ann.zone(
            8,
            30,
            50.0,
            45.8,
            C.violet,
            text: 'BULLISH OB',
            id: 'ob',
            start: .3,
            end: .65,
          ),
          Ann.zone(
            8,
            30,
            54.0,
            50.0,
            C.green,
            text: 'FVG',
            id: 'fvg',
            start: .5,
            end: .85,
          ),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _wait, _wait]),
      ),
      LessonStep(
        title: 'Step 4: discount filter',
        sub: 'Buy cheap',
        caption: 'Draw the 50 percent level of the move. Our zone sits below it, in discount. If it were above, we would skip the trade.',
        visible: 14,
        overlays: [
          Ann.hline(4, 30, 58.5, C.amber, text: 'EQ 50%', start: .1, end: .5),
          Ann.tag(
            22,
            53,
            'DISCOUNT: BUY ZONE',
            C.green,
            temp: true,
            start: .5,
            end: .8,
          ),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _wait]),
      ),
      LessonStep(
        title: 'Step 5: does it respect?',
        sub: 'Wait for the tap',
        caption: 'Price pulls back into the fair value gap and stops. It does not close into the order block below. The zone is respected, so we can buy.',
        visible: 20,
        overlays: [
          Ann.ring(19, 51, C.green, start: .3, end: .5),
          Ann.tag(19, 61, 'HOLDS', C.green, temp: true, start: .45, end: .7),
          Ann.zone(
            8,
            30,
            50.0,
            45.8,
            C.green,
            text: 'OB: RESPECTED',
            id: 'ob',
            glow: true,
            grow: false,
            start: .5,
            end: .9,
          ),
          Ann.zone(
            8,
            30,
            54.0,
            50.0,
            C.green,
            text: 'FVG: HOLDS',
            id: 'fvg',
            glow: true,
            grow: false,
            start: .5,
            end: .9,
          ),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _pass]),
      ),
      LessonStep(
        title: 'The trade plan',
        sub: 'Entry, stop, target',
        caption: 'Buy at the gap. Put the stop just below the order block. Target the previous high. Risk is about six points, reward is about twenty.',
        visible: 28,
        overlays: [
          Ann.hline(
            19,
            30,
            51,
            C.cyan,
            text: 'ENTRY 51',
            dashed: false,
            start: .1,
            end: .35,
          ),
          Ann.hline(
            19,
            30,
            45.3,
            C.red,
            text: 'STOP 45.3',
            dashed: false,
            start: .2,
            end: .45,
          ),
          Ann.hline(
            19,
            30,
            71.3,
            C.green,
            text: 'TARGET 71.3',
            dashed: false,
            start: .3,
            end: .55,
          ),
          Ann.arrow(20, 52, 26, 80, C.green, start: .45, end: .9),
          Ann.tag(24, 60, 'RR 1:3.5', C.green, start: .8, end: .95),
        ],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _pass]),
      ),
    ],
    keyPoints: const [
      'Trade with the trend: bullish bias first, then a BOS with displacement.',
      'OB plus FVG at the same spot is a high quality entry zone.',
      'Only buy in discount (below 50 percent). Skip zones in premium.',
      'If price closes through the zone instead of holding, skip the trade.',
    ],
    quiz: const QuizQ(
      'Where do you look to buy in the continuation setup?',
      [
        'At the highest high',
        'Right after BOS, at any price',
        'On a pullback into an OB and FVG in discount',
        'Only when price breaks below the OB',
      ],
      2,
      'Patience: wait for price to return to the stacked zone in discount, then confirm it holds.',
    ),
  );
}

// ───────────────── Lesson 9 · Risk & the trade checklist ─────────────────
Lesson riskChecklist() {
  final b = buildLegs(50, [
    [60, 4], // idx 3
    [52, 3], // idx 6  entry
    [75, 8], // idx 14 target hit
  ], amp: 1.2);
  const labels = [
    'Bias aligned',
    'Liquidity swept',
    'CHoCH or BOS',
    'OB respected',
    'RR at least 1:2',
    'Risk 1% max',
  ];
  return Lesson(
    id: 'risk',
    title: 'Risk & Trade Checklist',
    hook: 'Size every trade the same way and only take A+ setups.',
    emoji: '09',
    accent: C.amber,
    candles: b.candles,
    steps: [
      LessonStep(
        title: 'Define your risk',
        sub: 'Entry to stop',
        caption: 'Before you enter, know where you are wrong. The distance from entry to stop is your risk. We call it one R.',
        visible: 7,
        overlays: [
          Ann.hline(
            6,
            17,
            52,
            C.cyan,
            text: 'ENTRY 52',
            dashed: false,
            start: .1,
            end: .4,
          ),
          Ann.hline(
            6,
            17,
            48,
            C.red,
            text: 'STOP 48',
            dashed: false,
            start: .2,
            end: .5,
          ),
          Ann.zone(6, 17, 52, 48, C.red, text: 'RISK = 1R', start: .4, end: .8),
        ],
      ),
      LessonStep(
        title: 'Plan the reward',
        sub: '1R, 2R, 3R',
        caption: 'Now stack reward in multiples of that risk. A target three times your risk is called one to three. Aim for at least one to two.',
        visible: 7,
        overlays: [
          Ann.zone(6, 17, 56, 52, C.green, text: '1R', start: .1, end: .35),
          Ann.zone(6, 17, 60, 56, C.green, text: '2R', start: .3, end: .55),
          Ann.zone(6, 17, 64, 60, C.green, text: '3R', start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Size the position',
        sub: 'Risk 1% of the account',
        caption: 'Risk one percent of your account. On ten thousand dollars that is one hundred dollars. With a four point stop, divide one hundred by four to get twenty five units.',
        visible: 7,
        overlays: [
          Ann.tag(
            12,
            44,
            'SIZE = RISK / STOP',
            C.amber,
            temp: true,
            start: .3,
            end: .6,
          ),
        ],
        checks: const [
          CheckItem('Account 10,000', CheckState.pass),
          CheckItem('Risk 1% = 100', CheckState.pass),
          CheckItem('Stop = 4 points', CheckState.pass),
          CheckItem('Size = 25 units', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Win or lose, same math',
        sub: 'Edge over many trades',
        caption: 'If price hits three R you make three hundred. If it hits the stop you lose one hundred. At one to three you only need to win one trade in four to break even.',
        visible: 15,
        overlays: [
          Ann.arrow(7, 53, 14, 75, C.green, start: .1, end: .7),
          Ann.tag(13, 79, '+3R', C.green, start: .65, end: .9),
        ],
        checks: const [
          CheckItem('Win = +300', CheckState.pass),
          CheckItem('Loss = -100', CheckState.fail),
          CheckItem('Break even at 25% wins', CheckState.wait),
        ],
      ),
      LessonStep(
        title: 'The A+ checklist',
        sub: 'No box, no trade',
        caption: 'Before every trade run this list. Bias, sweep, structure shift, respected order block, good reward to risk, and capped risk. If one box is empty, you skip it.',
        visible: 15,
        overlays: const [],
        checks: _pipe(labels, [_pass, _pass, _pass, _pass, _pass, _pass]),
      ),
    ],
    keyPoints: const [
      'Risk a fixed small percent per trade (1 percent is a common ceiling).',
      'Position size = money at risk divided by stop distance.',
      'At 1:3 you break even winning only 25 percent of trades.',
      'Educational content only, not financial advice. Practice on a demo account first.',
    ],
    quiz: const QuizQ(
      'You risk 100 dollars and your stop is 4 points. What size do you trade?',
      ['10 units', '25 units', '40 units', '100 units'],
      1,
      '100 divided by 4 equals 25 units, so a 4 point loss costs exactly 100.',
    ),
  );
}
