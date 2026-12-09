import '../core/theme.dart';
import 'models.dart';

// ───────────────────────── Lesson 3 · Order Block ─────────────────────────
Lesson orderBlock() {
  final b = buildLegs(50, [
    [58, 3], // idx 2  swing high 58
    [44, 6], // idx 8  last down candle = order block
    [70, 4], // idx 12 impulse, breaks 58
    [45, 6], // idx 18 retest of the block
    [82, 8], // idx 26 continuation
  ], amp: 1.2);
  const zTop = 47.5, zBot = 42.8;
  return Lesson(
    id: 'orderblock',
    title: 'Order Blocks',
    hook: 'Find the footprint banks leave before a big move.',
    emoji: '03',
    accent: C.violet,
    candles: b.candles,
    steps: [
      LessonStep(
        title: 'Find the impulse',
        sub: 'A strong move that breaks structure',
        caption: 'Look for an explosive move that breaks the previous high. Big money was behind it.',
        visible: 13,
        overlays: [
          Ann.hline(2, 14, 59, C.cyan, text: 'BOS', start: .2, end: .5),
          Ann.arrow(9, 46, 12, 70, C.green, start: .35, end: .8),
          Ann.tag(11, 78, 'IMPULSE', C.green, start: .75, end: .95),
        ],
      ),
      LessonStep(
        title: 'Mark the last down candle',
        sub: 'Where the move began',
        caption: 'Walk back to the last bearish candle before the impulse. This is the order block (OB).',
        visible: 13,
        overlays: [
          Ann.candleHL(8, C.violet, start: .15, end: .45, temp: false),
          Ann.tag(8, 38, 'ORDER BLOCK', C.violet, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Draw the zone',
        sub: 'High to low of that candle',
        caption: 'Stretch the zone to the right. Unfilled orders from the big buyers may still be waiting here.',
        visible: 13,
        overlays: [
          Ann.zone(
            8,
            28,
            zTop,
            zBot,
            C.violet,
            text: 'BULLISH OB',
            start: .1,
            end: .65,
          ),
        ],
      ),
      LessonStep(
        title: 'Price returns',
        sub: 'Mitigation / retest',
        caption: 'Price drifts back into the zone. This is where smart money adds more buy orders.',
        visible: 19,
        overlays: [
          Ann.ring(18, 45, C.amber, start: .55, end: .75),
          Ann.tag(18, 58, 'RETEST', C.amber, start: .7, end: .9),
        ],
      ),
      LessonStep(
        title: 'Entry, stop, target',
        sub: 'Plan the trade',
        caption: 'Enter at the zone, stop just under it, target the next high. Risk is small, reward is large.',
        visible: 27,
        overlays: [
          Ann.hline(
            18,
            28,
            41.5,
            C.red,
            text: 'STOP',
            start: .1,
            end: .4,
            dashed: false,
          ),
          Ann.hline(
            18,
            28,
            80,
            C.green,
            text: 'TARGET',
            start: .2,
            end: .5,
            dashed: false,
          ),
          Ann.arrow(19, 47, 26, 80, C.green, start: .4, end: .9),
        ],
      ),
    ],
    keyPoints: const [
      'A bullish OB is the last DOWN candle before an impulse that breaks structure.',
      'A bearish OB is the last UP candle before a bearish impulse.',
      'Best OBs also sweep liquidity or leave a Fair Value Gap.',
      'Put the stop just beyond the block. If it breaks, the idea is wrong.',
    ],
    quiz: const QuizQ(
      'Which candle is a bullish order block?',
      [
        'The first up candle of the impulse',
        'The last down candle before the impulse',
        'The highest candle',
        'Any doji candle',
      ],
      1,
      'The last bearish candle before a bullish impulse marks where large buy orders were placed.',
    ),
  );
}

// ───────────────────────── Lesson 4 · Fair Value Gap ─────────────────────────
Lesson fairValueGap() {
  final ctx = buildLegs(40, [
    [46, 4], // idx 3
  ], amp: 1.0);
  final tail = buildLegs(66, [
    [72, 3], // idx 0..2 → 7..9
    [51, 5], // idx 10..14 pullback fills the gap
    [84, 6], // idx 15..20
  ], amp: 1.1);
  final candles = <Candle>[
    ...ctx.candles,
    const Candle(46, 49, 45, 48.5), // 4  candle 1
    const Candle(48.5, 63, 48, 62), // 5  candle 2 (big)
    const Candle(62, 68, 54, 66), // 6  candle 3
    ...tail.candles,
  ];
  return Lesson(
    id: 'fvg',
    title: 'Fair Value Gap',
    hook: 'Spot the imbalance price loves to come back and fill.',
    emoji: '04',
    accent: C.green,
    candles: candles,
    steps: [
      LessonStep(
        title: 'Three candles',
        sub: 'One big candle in the middle',
        caption: 'Watch a strong move of three candles. The middle one is very large.',
        visible: 7,
        overlays: [
          Ann.candleHL(4, C.cyan, start: .1, end: .3),
          Ann.candleHL(5, C.cyan, start: .3, end: .5),
          Ann.candleHL(6, C.cyan, start: .5, end: .7),
          Ann.tag(4, 56, '1', C.cyan, start: .2, end: .35),
          Ann.tag(5, 70, '2', C.cyan, start: .4, end: .55),
          Ann.tag(6, 76, '3', C.cyan, start: .6, end: .75),
        ],
      ),
      LessonStep(
        title: 'Find the gap',
        sub: 'High of 1 vs low of 3',
        caption: 'The wick of candle 1 and the wick of candle 3 do not touch. The empty space between them is the Fair Value Gap.',
        visible: 7,
        overlays: [
          Ann.hline(
            3,
            8,
            49,
            C.amber,
            text: 'high of 1',
            start: .1,
            end: .4,
            temp: true,
          ),
          Ann.hline(
            3,
            8,
            54,
            C.amber,
            text: 'low of 3',
            start: .3,
            end: .6,
            temp: true,
          ),
          Ann.zone(4, 17, 54, 49, C.green, text: 'FVG', start: .5, end: .95),
        ],
      ),
      LessonStep(
        title: 'Why it matters',
        sub: 'Imbalance',
        caption: 'Buyers were so aggressive that sellers had no time to trade here. Price often returns to rebalance.',
        visible: 10,
        overlays: [Ann.tag(5, 82, 'IMBALANCE', C.green, start: .3, end: .6)],
      ),
      LessonStep(
        title: 'Price returns',
        sub: 'Pullback into the gap',
        caption: 'After the move, price pulls back and enters the gap. This is your entry area.',
        visible: 15,
        overlays: [
          Ann.ring(14, 51, C.amber, start: .5, end: .7),
          Ann.tag(14, 60, 'ENTRY', C.amber, start: .65, end: .9),
        ],
      ),
      LessonStep(
        title: 'Gap respected',
        sub: 'Bounce and continue',
        caption: 'Price fills part of the gap and bounces. The trend continues from the imbalance.',
        visible: 21,
        overlays: [
          Ann.arrow(15, 52, 20, 82, C.green, start: .1, end: .8),
          Ann.tag(12, 80, 'BULLISH REACTION', C.green, start: .6, end: .9),
        ],
      ),
    ],
    keyPoints: const [
      'Bullish FVG: candle 1 high is BELOW candle 3 low. The gap sits between them.',
      'Bearish FVG: candle 1 low is ABOVE candle 3 high.',
      'Price often returns to fill part or all of the gap, then continues.',
      'Combine with an order block or a sweep for stronger setups.',
    ],
    quiz: const QuizQ(
      'What makes up a bullish Fair Value Gap?',
      [
        'Candle 1 low touches candle 3 high',
        'Candle 1 high is below candle 3 low',
        'Two doji candles in a row',
        'A wick above equal highs',
      ],
      1,
      'The gap is the untraded space between candle 1\'s high and candle 3\'s low.',
    ),
  );
}

// ───────────────────────── Lesson 5 · Premium & Discount ─────────────────────────
Lesson premiumDiscount() {
  final b = buildLegs(55, [
    [40, 3], // idx 2 range low
    [85, 7], // idx 9 range high
    [47, 6], // idx 15 retrace into discount
    [78, 6], // idx 21 rally
  ], amp: 1.2);
  return Lesson(
    id: 'premium',
    title: 'Premium & Discount',
    hook: 'Buy cheap, sell expensive: where is price inside the range?',
    emoji: '05',
    accent: C.red,
    candles: b.candles,
    steps: [
      LessonStep(
        title: 'Mark the range',
        sub: 'Swing low to swing high',
        caption: 'Pick the latest major swing low and swing high. This is the dealing range.',
        visible: 10,
        overlays: [
          Ann.hline(
            2,
            24,
            86.3,
            C.cyan,
            text: 'range high',
            start: .2,
            end: .55,
            dashed: false,
          ),
          Ann.hline(
            2,
            24,
            38.7,
            C.cyan,
            text: 'range low',
            start: .3,
            end: .65,
            dashed: false,
          ),
        ],
      ),
      LessonStep(
        title: 'Find equilibrium',
        sub: 'The 50% level',
        caption: 'Cut the range in half. Price above is expensive, price below is cheap.',
        visible: 10,
        overlays: [
          Ann.hline(2, 24, 62.5, C.amber, text: 'EQ 50%', start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'Premium vs Discount',
        sub: 'Two halves of the range',
        caption: 'Top half = premium, where smart money sells. Bottom half = discount, where smart money buys.',
        visible: 10,
        overlays: [
          Ann.zone(
            2,
            24,
            86.3,
            62.5,
            C.red,
            text: 'PREMIUM: LOOK TO SELL',
            start: .1,
            end: .55,
          ),
          Ann.zone(
            2,
            24,
            62.5,
            38.7,
            C.green,
            text: 'DISCOUNT: LOOK TO BUY',
            start: .35,
            end: .8,
          ),
        ],
      ),
      LessonStep(
        title: 'Wait for discount',
        sub: 'Patience pays',
        caption: 'In an uptrend, don\'t chase highs. Wait for price to drop into the discount half, ideally at an OB or FVG.',
        visible: 16,
        overlays: [
          Ann.ring(15, 47, C.green, start: .5, end: .7),
          Ann.tag(15, 55, 'BUY HERE', C.green, start: .65, end: .9),
        ],
      ),
      LessonStep(
        title: 'Sell at premium',
        sub: 'Take profit up high',
        caption: 'Price rallies into premium. That is where you take profits, not where you open new buys.',
        visible: 22,
        overlays: [
          Ann.arrow(16, 49, 21, 77, C.green, start: .1, end: .7),
          Ann.tag(21, 90, 'TAKE PROFIT', C.red, start: .65, end: .9),
        ],
      ),
    ],
    keyPoints: const [
      'Equilibrium = 50% of the current dealing range.',
      'Buy in discount (below 50%), sell in premium (above 50%).',
      'Never buy at premium in an uptrend: your risk to reward is poor.',
      'Stack it: discount + order block + FVG is a high quality zone.',
    ],
    quiz: const QuizQ(
      'You are bullish. Where do you look for buys?',
      [
        'Above the 50% level',
        'Exactly at range high',
        'Below the 50% level',
        'Anywhere, location does not matter',
      ],
      2,
      'Buys belong in discount, below equilibrium, where price is cheaper relative to the range.',
    ),
  );
}
