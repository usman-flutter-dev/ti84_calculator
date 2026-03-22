// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/calculator_controller.dart';
// import 'calc_key.dart';

// // ══════════════════════════════════════════════════════════════
// //  CalculatorKeypad
// //  All keys laid out in a clean modern grid.
// //  Matches TI-84 Plus CE key functions exactly.
// //
// //  Layout (top → bottom):
// //   Row 0: 2nd  alpha  mode  del  (4 wide)
// //   Row 1: math apps  prgm  vars  clear  (5)
// //   Row 2: x⁻¹  sin  cos  tan  ^  (5)
// //   Row 3: x²   √    log  ln   ÷  (5 — ÷ = ops)
// //   Row 4: 7    8    9    ×       (4 + ops)
// //   Row 5: 4    5    6    −       (4 + ops)
// //   Row 6: 1    2    3    +       (4 + ops)
// //   Row 7: 0    .   (-)  enter   (4 wide)
// // ══════════════════════════════════════════════════════════════

// class CalculatorKeypad extends StatelessWidget {
//   const CalculatorKeypad({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final c = Get.find<CalculatorController>();
//     const g = 6.0; // gap between keys

//     return Padding(
//       padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
//       child: Column(
//         children: [
//           // ── Row 0: Control keys ──
//           _row([
//             CalcKey(
//               label: '2nd',
//               theme: KeyTheme.blue,
//               fontSize: 14,
//               onTap: c.toggle2nd,
//             ),
//             CalcKey(
//               label: 'alpha',
//               topLabel: 'A-lock',
//               theme: KeyTheme.green,
//               fontSize: 13,
//               onTap: c.toggleAlpha,
//             ),
//             CalcKey(
//               label: 'mode',
//               topLabel: 'quit',
//               theme: KeyTheme.dark,
//               fontSize: 13,
//               onTap: c.pressMode,
//             ),
//             CalcKey(
//               label: '⌫',
//               topLabel: 'ins',
//               theme: KeyTheme.red,
//               fontSize: 20,
//               onTap: c.backspace,
//             ),
//           ], gap: g),
//           SizedBox(height: g),

//           // ── Row 1: Feature keys ──
//           _row([
//             CalcKey(
//               label: 'math',
//               topLabel: 'test',
//               alphaLabel: 'A',
//               onTap: () => c.pressFeature('MATH'),
//             ),
//             CalcKey(
//               label: 'apps',
//               topLabel: 'angle',
//               alphaLabel: 'B',
//               onTap: () => c.pressFeature('APPS'),
//             ),
//             CalcKey(
//               label: 'prgm',
//               topLabel: 'draw',
//               alphaLabel: 'C',
//               onTap: () => c.pressFeature('PRGM'),
//             ),
//             CalcKey(
//               label: 'vars',
//               topLabel: 'distr',
//               alphaLabel: 'D',
//               onTap: () => c.pressFeature('VARS'),
//             ),
//             CalcKey(label: 'clear', onTap: c.pressClear, theme: KeyTheme.dark),
//           ], gap: g),
//           SizedBox(height: g),

//           // ── Row 2: Trig ──
//           _row([
//             CalcKey(
//               label: 'x⁻¹',
//               topLabel: 'matrix',
//               alphaLabel: 'D',
//               fontSize: 14,
//               onTap: () => c.insert2nd('matrix(', 'x^(-1)'),
//             ),
//             CalcKey(
//               label: 'sin',
//               topLabel: 'sin⁻¹',
//               alphaLabel: 'F',
//               onTap: () => c.insert2nd('asin(', 'sin('),
//             ),
//             CalcKey(
//               label: 'cos',
//               topLabel: 'cos⁻¹',
//               alphaLabel: 'G',
//               onTap: () => c.insert2nd('acos(', 'cos('),
//             ),
//             CalcKey(
//               label: 'tan',
//               topLabel: 'tan⁻¹',
//               alphaLabel: 'H',
//               onTap: () => c.insert2nd('atan(', 'tan('),
//             ),
//             CalcKey(
//               label: '^',
//               topLabel: 'π',
//               alphaLabel: 'I',
//               onTap: () => c.insert2nd('π', '^'),
//             ),
//           ], gap: g),
//           SizedBox(height: g),

//           // ── Row 3: Math functions + ÷ ──
//           _row([
//             CalcKey(
//               label: 'x²',
//               topLabel: '√',
//               alphaLabel: 'J',
//               fontSize: 14,
//               onTap: () => c.insert2nd('sqrt(', 'x^2'),
//             ),
//             CalcKey(
//               label: ',',
//               topLabel: 'EE',
//               alphaLabel: 'K',
//               fontSize: 16,
//               onTap: () => c.insert2nd(',', ','),
//             ),
//             CalcKey(
//               label: '(',
//               topLabel: '{',
//               alphaLabel: 'L',
//               fontSize: 16,
//               onTap: () => c.insert2nd('{', '('),
//             ),
//             CalcKey(
//               label: ')',
//               topLabel: '}',
//               alphaLabel: 'M',
//               fontSize: 16,
//               onTap: () => c.insert2nd('}', ')'),
//             ),
//             CalcKey(
//               label: 'log',
//               topLabel: '10ˣ',
//               alphaLabel: 'O',
//               onTap: () => c.insert2nd('10^(', 'log('),
//             ),
//           ], gap: g),
//           SizedBox(height: g),

//           // ── Numpad + ops section ──
//           // 4 numpad cols + 1 ops col on the right
//           Expanded(
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 // Left: 4×4 number grid
//                 Expanded(
//                   child: Column(
//                     children: [
//                       // Row 4: ln  7  8  9
//                       Expanded(
//                         child: _row(
//                           [
//                             CalcKey(
//                               label: 'ln',
//                               topLabel: 'eˣ',
//                               alphaLabel: 'T',
//                               onTap: () => c.insert2nd('e^(', 'ln('),
//                             ),
//                             CalcKey(
//                               label: '7',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'u',
//                               onTap: () => c.insertChar('7'),
//                             ),
//                             CalcKey(
//                               label: '8',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'v',
//                               onTap: () => c.insertChar('8'),
//                             ),
//                             CalcKey(
//                               label: '9',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'w',
//                               onTap: () => c.insertChar('9'),
//                             ),
//                           ],
//                           gap: g,
//                           expand: true,
//                         ),
//                       ),
//                       SizedBox(height: g),

//                       // Row 5: sto→  4  5  6
//                       Expanded(
//                         child: _row(
//                           [
//                             CalcKey(
//                               label: 'sto→',
//                               topLabel: 'rcl',
//                               alphaLabel: 'X',
//                               fontSize: 11,
//                               onTap: c.pressSto,
//                             ),
//                             CalcKey(
//                               label: '4',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'L4',
//                               onTap: () => c.insertChar('4'),
//                             ),
//                             CalcKey(
//                               label: '5',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'L5',
//                               onTap: () => c.insertChar('5'),
//                             ),
//                             CalcKey(
//                               label: '6',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'L6',
//                               onTap: () => c.insertChar('6'),
//                             ),
//                           ],
//                           gap: g,
//                           expand: true,
//                         ),
//                       ),
//                       SizedBox(height: g),

//                       // Row 6: stat  1  2  3
//                       Expanded(
//                         child: _row(
//                           [
//                             CalcKey(
//                               label: 'stat',
//                               topLabel: 'list',
//                               alphaLabel: 'D',
//                               fontSize: 12,
//                               onTap: () => c.pressFeature('STAT'),
//                             ),
//                             CalcKey(
//                               label: '1',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'L1',
//                               onTap: () => c.insertChar('1'),
//                             ),
//                             CalcKey(
//                               label: '2',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'L2',
//                               onTap: () => c.insertChar('2'),
//                             ),
//                             CalcKey(
//                               label: '3',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'L3',
//                               onTap: () => c.insertChar('3'),
//                             ),
//                           ],
//                           gap: g,
//                           expand: true,
//                         ),
//                       ),
//                       SizedBox(height: g),

//                       // Row 7: on  0  .  (-)
//                       Expanded(
//                         child: _row(
//                           [
//                             CalcKey(
//                               label: 'on',
//                               topLabel: 'off',
//                               fontSize: 13,
//                               onTap: () => c.pressFeature('ON'),
//                             ),
//                             CalcKey(
//                               label: '0',
//                               theme: KeyTheme.white,
//                               onTap: () => c.insertChar('0'),
//                             ),
//                             CalcKey(
//                               label: '.',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'i',
//                               fontSize: 20,
//                               onTap: () => c.insert2nd(':', '.'),
//                             ),
//                             CalcKey(
//                               label: '(-)',
//                               theme: KeyTheme.white,
//                               alphaLabel: 'ans',
//                               fontSize: 13,
//                               onTap: c.insertNeg,
//                             ),
//                           ],
//                           gap: g,
//                           expand: true,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 SizedBox(width: g),

//                 // Right: ops column (÷ × − + enter)
//                 SizedBox(
//                   width: 52,
//                   child: Column(
//                     children: [
//                       Expanded(
//                         child: CalcKey(
//                           label: '÷',
//                           theme: KeyTheme.orange,
//                           fontSize: 22,
//                           onTap: () => c.insertChar('/'),
//                         ),
//                       ),
//                       SizedBox(height: g),
//                       Expanded(
//                         child: CalcKey(
//                           label: '×',
//                           theme: KeyTheme.orange,
//                           fontSize: 22,
//                           onTap: () => c.insertChar('*'),
//                         ),
//                       ),
//                       SizedBox(height: g),
//                       Expanded(
//                         child: CalcKey(
//                           label: '−',
//                           theme: KeyTheme.orange,
//                           fontSize: 22,
//                           onTap: () => c.insertChar('-'),
//                         ),
//                       ),
//                       SizedBox(height: g),
//                       Expanded(
//                         child: CalcKey(
//                           label: '+',
//                           topLabel: 'mem',
//                           theme: KeyTheme.orange,
//                           fontSize: 22,
//                           onTap: () => c.insertChar('+'),
//                         ),
//                       ),
//                       SizedBox(height: g),
//                       // Enter — taller than others
//                       Expanded(
//                         flex: 1,
//                         child: CalcKey(
//                           label: 'enter',
//                           topLabel: 'ENTER',
//                           theme: KeyTheme.enter,
//                           fontSize: 13,
//                           onTap: c.pressEnter,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Build a horizontal row of keys with equal width
//   Widget _row(List<Widget> keys, {required double gap, bool expand = false}) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         for (int i = 0; i < keys.length; i++) ...[
//           if (i > 0) SizedBox(width: gap),
//           expand ? Expanded(child: keys[i]) : Expanded(child: keys[i]),
//         ],
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/calculator_controller.dart';
import 'calc_key.dart';

class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<CalculatorController>();
    const g = 5.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalH = constraints.maxHeight;
        final totalW = constraints.maxWidth;
        final rowH = (totalH * 0.11).clamp(36.0, 52.0);
        final opsW = (totalW * 0.13).clamp(44.0, 56.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // Row 0: 2nd  alpha  mode  del
              SizedBox(
                height: rowH,
                child: _row([
                  CalcKey(
                    label: '2nd',
                    theme: KeyTheme.blue,
                    fontSize: 14,
                    onTap: c.toggle2nd,
                  ),
                  CalcKey(
                    label: 'alpha',
                    theme: KeyTheme.green,
                    fontSize: 13,
                    topLabel: 'A-lock',
                    onTap: c.toggleAlpha,
                  ),
                  CalcKey(
                    label: 'mode',
                    theme: KeyTheme.dark,
                    fontSize: 13,
                    topLabel: 'quit',
                    onTap: c.pressMode,
                  ),
                  CalcKey(
                    label: '⌫',
                    theme: KeyTheme.red,
                    fontSize: 20,
                    topLabel: 'ins',
                    onTap: c.backspace,
                  ),
                ], gap: g),
              ),
              SizedBox(height: g),

              // Row 1: math  apps  prgm  vars  clear
              SizedBox(
                height: rowH,
                child: _row([
                  CalcKey(
                    label: 'math',
                    topLabel: 'test',
                    alphaLabel: 'A',
                    onTap: () => c.pressFeature('MATH'),
                  ),
                  CalcKey(
                    label: 'apps',
                    topLabel: 'angle',
                    alphaLabel: 'B',
                    onTap: () => c.pressFeature('APPS'),
                  ),
                  CalcKey(
                    label: 'prgm',
                    topLabel: 'draw',
                    alphaLabel: 'C',
                    onTap: () => c.pressFeature('PRGM'),
                  ),
                  CalcKey(
                    label: 'vars',
                    topLabel: 'distr',
                    alphaLabel: 'D',
                    onTap: () => c.pressFeature('VARS'),
                  ),
                  CalcKey(
                    label: 'clear',
                    theme: KeyTheme.dark,
                    onTap: c.pressClear,
                  ),
                ], gap: g),
              ),
              SizedBox(height: g),

              // Row 2: x⁻¹  sin  cos  tan  ^
              SizedBox(
                height: rowH,
                child: _row([
                  CalcKey(
                    label: 'x⁻¹',
                    topLabel: 'matrix',
                    alphaLabel: 'D',
                    fontSize: 14,
                    onTap: () => c.insert2nd('matrix(', 'x^(-1)'),
                  ),
                  CalcKey(
                    label: 'sin',
                    topLabel: 'sin⁻¹',
                    alphaLabel: 'F',
                    onTap: () => c.insert2nd('asin(', 'sin('),
                  ),
                  CalcKey(
                    label: 'cos',
                    topLabel: 'cos⁻¹',
                    alphaLabel: 'G',
                    onTap: () => c.insert2nd('acos(', 'cos('),
                  ),
                  CalcKey(
                    label: 'tan',
                    topLabel: 'tan⁻¹',
                    alphaLabel: 'H',
                    onTap: () => c.insert2nd('atan(', 'tan('),
                  ),
                  CalcKey(
                    label: '^',
                    topLabel: 'π',
                    alphaLabel: 'I',
                    onTap: () => c.insert2nd('π', '^'),
                  ),
                ], gap: g),
              ),
              SizedBox(height: g),

              // Row 3: x²  ,  (  )  log
              SizedBox(
                height: rowH,
                child: _row([
                  CalcKey(
                    label: 'x²',
                    topLabel: '√',
                    alphaLabel: 'J',
                    fontSize: 14,
                    onTap: () => c.insert2nd('sqrt(', 'x^2'),
                  ),
                  CalcKey(
                    label: ',',
                    topLabel: 'EE',
                    alphaLabel: 'K',
                    fontSize: 16,
                    onTap: () => c.insert2nd(',', ','),
                  ),
                  CalcKey(
                    label: '(',
                    topLabel: '{',
                    alphaLabel: 'L',
                    fontSize: 16,
                    onTap: () => c.insert2nd('{', '('),
                  ),
                  CalcKey(
                    label: ')',
                    topLabel: '}',
                    alphaLabel: 'M',
                    fontSize: 16,
                    onTap: () => c.insert2nd('}', ')'),
                  ),
                  CalcKey(
                    label: 'log',
                    topLabel: '10ˣ',
                    alphaLabel: 'O',
                    onTap: () => c.insert2nd('10^(', 'log('),
                  ),
                ], gap: g),
              ),
              SizedBox(height: g),

              // Numpad — fills remaining space
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: _row(
                              [
                                CalcKey(
                                  label: 'ln',
                                  topLabel: 'eˣ',
                                  alphaLabel: 'T',
                                  onTap: () => c.insert2nd('e^(', 'ln('),
                                ),
                                CalcKey(
                                  label: '7',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'u',
                                  onTap: () => c.insertChar('7'),
                                ),
                                CalcKey(
                                  label: '8',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'v',
                                  onTap: () => c.insertChar('8'),
                                ),
                                CalcKey(
                                  label: '9',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'w',
                                  onTap: () => c.insertChar('9'),
                                ),
                              ],
                              gap: g,
                              stretch: true,
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: _row(
                              [
                                CalcKey(
                                  label: 'sto→',
                                  topLabel: 'rcl',
                                  alphaLabel: 'X',
                                  fontSize: 11,
                                  onTap: c.pressSto,
                                ),
                                CalcKey(
                                  label: '4',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'L4',
                                  onTap: () => c.insertChar('4'),
                                ),
                                CalcKey(
                                  label: '5',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'L5',
                                  onTap: () => c.insertChar('5'),
                                ),
                                CalcKey(
                                  label: '6',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'L6',
                                  onTap: () => c.insertChar('6'),
                                ),
                              ],
                              gap: g,
                              stretch: true,
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: _row(
                              [
                                CalcKey(
                                  label: 'stat',
                                  topLabel: 'list',
                                  alphaLabel: 'D',
                                  fontSize: 12,
                                  onTap: () => c.pressFeature('STAT'),
                                ),
                                CalcKey(
                                  label: '1',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'L1',
                                  onTap: () => c.insertChar('1'),
                                ),
                                CalcKey(
                                  label: '2',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'L2',
                                  onTap: () => c.insertChar('2'),
                                ),
                                CalcKey(
                                  label: '3',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'L3',
                                  onTap: () => c.insertChar('3'),
                                ),
                              ],
                              gap: g,
                              stretch: true,
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: _row(
                              [
                                CalcKey(
                                  label: 'on',
                                  topLabel: 'off',
                                  fontSize: 13,
                                  onTap: () => c.pressFeature('ON'),
                                ),
                                CalcKey(
                                  label: '0',
                                  theme: KeyTheme.white,
                                  onTap: () => c.insertChar('0'),
                                ),
                                CalcKey(
                                  label: '.',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'i',
                                  fontSize: 20,
                                  onTap: () => c.insert2nd(':', '.'),
                                ),
                                CalcKey(
                                  label: '(-)',
                                  theme: KeyTheme.white,
                                  alphaLabel: 'ans',
                                  fontSize: 13,
                                  onTap: c.insertNeg,
                                ),
                              ],
                              gap: g,
                              stretch: true,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: g),

                    // Ops column
                    SizedBox(
                      width: opsW,
                      child: Column(
                        children: [
                          Expanded(
                            child: CalcKey(
                              label: '÷',
                              theme: KeyTheme.orange,
                              fontSize: 22,
                              onTap: () => c.insertChar('/'),
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: CalcKey(
                              label: '×',
                              theme: KeyTheme.orange,
                              fontSize: 22,
                              onTap: () => c.insertChar('*'),
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: CalcKey(
                              label: '−',
                              theme: KeyTheme.orange,
                              fontSize: 22,
                              onTap: () => c.insertChar('-'),
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: CalcKey(
                              label: '+',
                              topLabel: 'mem',
                              theme: KeyTheme.orange,
                              fontSize: 22,
                              onTap: () => c.insertChar('+'),
                            ),
                          ),
                          SizedBox(height: g),
                          Expanded(
                            child: CalcKey(
                              label: 'enter',
                              topLabel: 'ENTER',
                              theme: KeyTheme.enter,
                              fontSize: 12,
                              onTap: c.pressEnter,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(List<Widget> keys, {required double gap, bool stretch = false}) {
    return Row(
      crossAxisAlignment: stretch
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        for (int i = 0; i < keys.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(child: keys[i]),
        ],
      ],
    );
  }
}
