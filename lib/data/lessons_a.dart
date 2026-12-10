import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'models.dart';

// ───────────────────────── Lesson 1 · Market Structure ─────────────────────────
Lesson marketStructure() {
  final b = buildLegs(30, [
    [50, 6], // 0 → idx 5  swing high
    [40, 4], // 1 → idx 9  swing low
    [66, 6], // 2 → idx 15 HH
    [54, 4], // 3 → idx 19 HL
    [80, 6], // 4 → idx 25 HH
    [68, 4], // 5 → idx 29 HL
    [94, 5], // 6 → idx 34 HH (BOS)
    [80, 4], // 7 → idx 38 HL
    [62, 6], // 8 → idx 44 CHoCH
  ]);
  return Lesson(
    id: 'structure',
    title: 'Market Structure',
    hook: 'Read the trend like a map: swings, BOS and CHoCH.',
    emoji: '01',
    accent: C.cyan,
    candles: b.candles,
    steps: [
      LessonStep(
        title: 'Swing points',
        sub: 'Highs & lows',
        caption: 'Price moves in waves. Every turn creates a swing high (SH) or a swing low (SL).',
        visible: 20,
        overlays: [
          Ann.ring(5, 50, C.cyan, start: .45, end: .6, temp: true),
          Ann.tag(5, 56, 'SH', C.cyan, start: .55, end: .7, temp: true),
          Ann.ring(9, 40, C.cyan, start: .6, end: .75, temp: true),
          Ann.tag(9, 31, 'SL', C.cyan, start: .7, end: .85, temp: true),
          Ann.ring(15, 66, C.cyan, start: .7, end: .85, temp: true),
          Ann.tag(15, 72, 'SH', C.cyan, start: .78, end: .92, temp: true),
          Ann.ring(19, 54, C.cyan, start: .8, end: .92, temp: true),
          Ann.tag(19, 45, 'SL', C.cyan, start: .85, end: .98, temp: true),
        ],
      ),
      LessonStep(
        title: 'Uptrend = HH + HL',
        sub: 'Higher highs, higher lows',
        caption: 'Each high is higher than the last (HH) and each low is higher too (HL). That is a bullish structure.',
        visible: 26,
        overlays: [
          Ann.path(
            const [
              Offset(5, 50),
              Offset(9, 40),
              Offset(15, 66),
              Offset(19, 54),
              Offset(25, 80),
            ],
            C.green,
            start: .05,
            end: .7,
          ),
          Ann.tag(15, 78, 'HH', C.green, start: .5, end: .62),
          Ann.tag(19, 45, 'HL', C.green, start: .58, end: .7),
          Ann.tag(25, 92, 'HH', C.green, start: .7, end: .85),
        ],
      ),
      LessonStep(
        title: 'Break of Structure',
        sub: 'BOS = trend continues',
        caption: 'Price closes above the previous high. That is a BOS: buyers are still in control.',
        visible: 35,
        overlays: [
          Ann.hline(
            25,
            38,
            80,
            C.green,
            text: 'prior high',
            start: .35,
            end: .7,
          ),
          Ann.ring(32, 80, C.green, start: .65, end: .8),
          Ann.tag(33, 100, 'BOS', C.green, start: .72, end: .9),
        ],
      ),
      LessonStep(
        title: 'The pullback',
        sub: 'A new higher low',
        caption: 'After the break, price pulls back and holds above the old high. That low is the last higher low (HL).',
        visible: 39,
        overlays: [
          Ann.ring(38, 80, C.amber, start: .4, end: .6),
          Ann.tag(38, 71, 'LAST HL', C.amber, start: .55, end: .8),
        ],
      ),
      LessonStep(
        title: 'Change of Character',
        sub: 'CHoCH = trend may flip',
        caption: 'This time price closes BELOW the last higher low. That break is a CHoCH, the first warning of a reversal.',
        visible: 45,
        overlays: [
          Ann.hline(
            38,
            46,
            80,
            C.red,
            text: 'last HL',
            start: .1,
            end: .35,
            dashed: true,
          ),
          Ann.arrow(42, 90, 44, 66, C.red, start: .3, end: .75),
          Ann.ring(39, 80, C.red, start: .55, end: .72),
          Ann.tag(40, 92, 'CHoCH', C.red, start: .7, end: .9),
        ],
      ),
      LessonStep(
        title: 'Your playbook',
        sub: 'Bias for the next trade',
        caption: 'BOS = continue with the trend. CHoCH = stop buying, start looking for sells on the retrace.',
        visible: 45,
        overlays: [
          Ann.zone(
            38,
            47,
            94,
            56,
            C.red,
            text: 'SELL BIAS',
            start: .1,
            end: .6,
          ),
        ],
      ),
    ],
    keyPoints: const [
      'Uptrend = higher highs + higher lows. Downtrend = lower lows + lower highs.',
      'BOS: a close beyond the last swing in trend direction. The trend continues.',
      'CHoCH: a close beyond the last swing AGAINST the trend. The first sign of a flip.',
      'Use candle closes, not wicks, to confirm a break.',
    ],
    quiz: const QuizQ(
      'In an uptrend, price closes below the last higher low. What is this?',
      ['BOS', 'CHoCH', 'Fair Value Gap', 'Liquidity sweep'],
      1,
      'A close against the trend beyond the last protected swing is a Change of Character (CHoCH).',
    ),
  );
}

// ───────────────────────── Lesson 2 · Liquidity ─────────────────────────
Lesson liquidity() {
  final head = buildLegs(50, [
    [70, 5], // idx 4  first high
    [60, 3], // idx 7
    [70.5, 4], // idx 11 equal high
    [62, 3], // idx 14
    [70, 4], // idx 18 third touch
    [58, 3], // idx 21
  ], amp: 1.3);
  final tail = buildLegs(68.5, [
    [52, 6], // idx 23..28 reversal
    [40, 6], // idx 29..34 target
  ], amp: 1.3);
  final candles = <Candle>[
    ...head.candles,
    const Candle(
      58,
      78.5,
      57,
      68.5,
    ), // idx 22: wick above the highs, closes back below
    ...tail.candles,
  ];
  return Lesson(
    id: 'liquidity',
    title: 'Liquidity & Sweeps',
    hook: 'Why price hunts equal highs before it reverses.',
    emoji: '02',
    accent: C.amber,
    candles: candles,
    steps: [
      LessonStep(
        title: 'Equal highs',
        sub: 'The crowd\'s favorite level',
        caption: 'Price taps the same high three times. Retail traders see resistance and put stop losses just above it.',
        visible: 19,
        overlays: [
          Ann.hline(
            3,
            22,
            71,
            C.amber,
            text: 'equal highs',
            start: .3,
            end: .7,
          ),
          Ann.ring(4, 71.4, C.amber, start: .5, end: .65),
          Ann.ring(11, 71.8, C.amber, start: .6, end: .75),
          Ann.ring(18, 71.1, C.amber, start: .7, end: .85),
        ],
      ),
      LessonStep(
        title: 'A pool of orders',
        sub: 'Buy-side liquidity',
        caption: 'Above those highs sit stop losses of sellers and breakout buy orders. Big players need that volume to fill large orders.',
        visible: 19,
        overlays: [
          Ann.zone(
            3,
            22,
            78,
            71.5,
            C.amber,
            text: 'BUY-SIDE LIQUIDITY',
            start: .1,
            end: .6,
          ),
          Ann.tag(
            12,
            84,
            'RESTING ORDERS',
            C.amber,
            start: .55,
            end: .8,
            temp: true,
          ),
        ],
      ),
      LessonStep(
        title: 'The sweep',
        sub: 'Wick through, then rejected',
        caption: 'Price spikes above the highs, triggers the stops, and snaps back. That is a liquidity sweep.',
        visible: 23,
        overlays: [
          Ann.arrow(21, 60, 22, 77, C.amber, start: .1, end: .5, temp: true),
          Ann.ring(22, 78.5, C.red, start: .45, end: .65),
          Ann.tag(26, 80, 'SWEEP', C.red, start: .6, end: .85, temp: true),
        ],
      ),
      LessonStep(
        title: 'Smart money sells',
        sub: 'Orders filled, now reverse',
        caption: 'Big sellers got the liquidity they needed. With the buyers trapped, price drops hard.',
        visible: 29,
        overlays: [
          Ann.arrow(23, 74, 28, 54, C.red, start: .2, end: .7),
          Ann.tag(
            30,
            78,
            'TRAPPED BUYERS',
            C.red,
            start: .6,
            end: .9,
            temp: true,
          ),
        ],
      ),
      LessonStep(
        title: 'The target',
        sub: 'Sell-side liquidity',
        caption: 'Price now heads for the next pool: the lows below. Plan your trade from the sweep to that target.',
        visible: 35,
        overlays: [
          Ann.hline(
            7,
            38,
            58,
            C.cyan,
            text: 'sell-side liquidity',
            start: .1,
            end: .5,
          ),
          Ann.arrow(29, 52, 34, 41, C.cyan, start: .4, end: .8),
          Ann.tag(34, 34, 'TARGET', C.cyan, start: .75, end: .95),
        ],
      ),
    ],
    keyPoints: const [
      'Liquidity = clusters of resting orders, usually behind obvious highs and lows.',
      'Equal highs/lows are magnets because many stop losses sit beyond them.',
      'A sweep is a wick through the level followed by a close back inside.',
      'After a sweep, look for a CHoCH to confirm the reversal before entering.',
    ],
    quiz: const QuizQ(
      'Where does buy-side liquidity usually rest?',
      [
        'Below equal lows',
        'Above equal highs',
        'Inside a Fair Value Gap',
        'At the 50% level',
      ],
      1,
      'Buy-side liquidity sits above highs: sellers\' stop losses and breakout buy orders.',
    ),
  );
}
