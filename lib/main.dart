import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:worms_arena/bots.dart';
import 'package:worms_arena/food.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WormsArenaScreen(),
    ),
  );
}

class WormsArenaScreen extends StatefulWidget {
  const WormsArenaScreen({super.key});

  @override
  State<WormsArenaScreen> createState() => _WormsArenaScreenState();
}

class _WormsArenaScreenState extends State<WormsArenaScreen> {
  late final WormsArenaGame _game;

  @override
  void initState() {
    super.initState();
    _game = WormsArenaGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101522),
      body: Stack(
        children: [
          GameWidget<WormsArenaGame>(game: _game),

          // شريط النقاط والطول في الأعلى
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: _game.scoreNotifier,
                    builder: (_, score, __) => _StatBadge(
                      label: 'النقاط',
                      value: '$score',
                      color: const Color(0xFFFFBE0B),
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _game.gameOverNotifier,
                    builder: (_, isGameOver, __) {
                      if (isGameOver) return const SizedBox.shrink();
                      return ValueListenableBuilder<bool>(
                        valueListenable: _game.pausedNotifier,
                        builder: (_, isPaused, __) => IconButton(
                          onPressed: isPaused ? _game.resumeGame : _game.pauseGame,
                          icon: Icon(
                            isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFF1A2234).withValues(alpha: 0.9),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // نافذة الإيقاف المؤقت
          ValueListenableBuilder<bool>(
            valueListenable: _game.pausedNotifier,
            builder: (_, isPaused, __) {
              if (!isPaused || _game.gameOverNotifier.value) {
                return const SizedBox.shrink();
              }
              return Container(
                color: Colors.black.withValues(alpha: 0.65),
                alignment: Alignment.center,
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2234),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'اللعبة متوقفة مؤقتاً',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00BBF9),
                            foregroundColor: const Color(0xFF0B0F19),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _game.resumeGame,
                          child: const Text(
                            'استئناف',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFBE0B),
                            foregroundColor: const Color(0xFF0B0F19),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _game.restartGame,
                          child: const Text(
                            'العب مجدداً',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // نافذة الخسارة وإعادة اللعب
          ValueListenableBuilder<bool>(
            valueListenable: _game.gameOverNotifier,
            builder: (_, isGameOver, __) {
              if (!isGameOver) return const SizedBox.shrink();
              return Container(
                color: Colors.black.withValues(alpha: 0.72),
                alignment: Alignment.center,
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2234),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'انتهت الجولة!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ValueListenableBuilder<int>(
                        valueListenable: _game.scoreNotifier,
                        builder: (_, score, __) => Text(
                          'نقاطك: $score',
                          style: const TextStyle(
                            color: Color(0xFFFFBE0B),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ValueListenableBuilder<int>(
                        valueListenable: _game.lengthNotifier,
                        builder: (_, length, __) => Text(
                          'أقصى طول: $length',
                          style: const TextStyle(
                            color: Color(0xFF00F5D4),
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00BBF9),
                            foregroundColor: const Color(0xFF0B0F19),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _game.restartGame,
                          child: const Text(
                            'العب مجدداً',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2234).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class WormsArenaGame extends FlameGame with PanDetector {
  static const double arenaRadius = 4000;
  static const double zoneEdgeInset = 90;
  static const double normalSpeed = 195;
  static const double boostSpeed = 320;
  static const double baseSegmentSpacing = 12;

  late final WormPlayer worm;
  late final FoodSpawner foodSpawner;
  late final BotSpawner botSpawner;
  Vector2? targetDirection;

  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> lengthNotifier = ValueNotifier<int>(5);
  final ValueNotifier<bool> gameOverNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> pausedNotifier = ValueNotifier<bool>(false);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    world.add(ArenaBackground(radius: arenaRadius));

    foodSpawner = FoodSpawner(targetFoodCount: 10000);
    world.add(foodSpawner);

    botSpawner = BotSpawner(targetBotCount: 30);
    world.add(botSpawner);

    worm = WormPlayer(startPosition: Vector2.zero());
    world.add(worm);
    camera.follow(worm.head);
    camera.viewfinder.zoom = 1.0;

    scoreNotifier.value = 0;
    lengthNotifier.value = worm.segmentCount;
    gameOverNotifier.value = false;
    pausedNotifier.value = false;
    paused = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final targetZoom = worm._targetCameraZoom;
    camera.viewfinder.zoom +=
        (targetZoom - camera.viewfinder.zoom) * min(1.0, dt * 7.0);

    final zoom = camera.viewfinder.zoom;
    final halfW = (size.x / 2) / zoom;
    final halfH = (size.y / 2) / zoom;
    final maxCamX = max(0.0, arenaRadius - halfW);
    final maxCamY = max(0.0, arenaRadius - halfH);
    camera.viewfinder.position = Vector2(
      worm.head.position.x.clamp(-maxCamX, maxCamX),
      worm.head.position.y.clamp(-maxCamY, maxCamY),
    );
  }

  void pauseGame() {
    if (gameOverNotifier.value || pausedNotifier.value) return;
    targetDirection = null;
    paused = true;
    pausedNotifier.value = true;
  }

  void resumeGame() {
    if (!pausedNotifier.value) return;
    targetDirection = null;
    paused = false;
    pausedNotifier.value = false;
  }

  void restartGame() {
    targetDirection = null;
    paused = false;
    pausedNotifier.value = false;
    for (final bot in world.children.whereType<BotWorm>().toList()) {
      bot.removeFromParent();
    }
    worm.reset(Vector2.zero());
    camera.viewfinder.zoom = 1.0;
    foodSpawner.spawnFoodAroundWorm(worm.head.position);
    scoreNotifier.value = 0;
    lengthNotifier.value = worm.segmentCount;
    gameOverNotifier.value = false;
    botSpawner = BotSpawner(targetBotCount: 30);
    world.add(botSpawner);
  }

  @override
  void onPanStart(DragStartInfo info) {
    if (pausedNotifier.value) return;
    _updateTargetFromScreen(info.eventPosition.global);
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (pausedNotifier.value) return;
    _updateTargetFromScreen(info.eventPosition.global);
  }

  @override
  void onPanEnd(DragEndInfo info) {
    targetDirection = null;
  }

  @override
  void onPanCancel() {
    targetDirection = null;
  }

  void _updateTargetFromScreen(Vector2 screenPos) {
    final center = size / 2;
    final delta = screenPos - center;
    if (delta.length > 8) {
      targetDirection = delta.normalized();
    }
  }
}

class ArenaBackground extends PositionComponent {
  final double radius;
  double _glowPhase = 0;

  ArenaBackground({required this.radius});

  @override
  void update(double dt) {
    super.update(dt);
    _glowPhase += dt * 4;
  }

  @override
  void render(Canvas canvas) {
    final bgPaint = Paint()..color = const Color(0xFF101522);
    canvas.drawRect(
      Rect.fromLTRB(-radius - 300, -radius - 300, radius + 300, radius + 300),
      bgPaint,
    );

    final gridPaint = Paint()
      ..color = const Color(0x18FFFFFF)
      ..strokeWidth = 1;

    const step = 60.0;
    for (double x = -radius; x <= radius; x += step) {
      canvas.drawLine(Offset(x, -radius), Offset(x, radius), gridPaint);
    }
    for (double y = -radius; y <= radius; y += step) {
      canvas.drawLine(Offset(-radius, y), Offset(radius, y), gridPaint);
    }

    final pulse = 0.5 + 0.5 * sin(_glowPhase);
    const liftOffset = 40.0;
    const inset = WormsArenaGame.zoneEdgeInset;
    final zoneRect = Rect.fromLTRB(
      -radius + inset,
      -radius - liftOffset + inset,
      radius - inset,
      radius - liftOffset - inset,
    );

    final outerGlowPaint = Paint()
      ..color = const Color(0xFFFF002B).withValues(alpha: 0.25 + pulse * 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22 + pulse * 14
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 + pulse * 14);
    canvas.drawRect(zoneRect, outerGlowPaint);

    final borderPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFFFF1E42),
        const Color(0xFFFF6B6B),
        pulse,
      )!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 + pulse * 4;
    canvas.drawRect(zoneRect, borderPaint);
  }
}

class WormHeadAnchor extends PositionComponent {
  WormHeadAnchor({required Vector2 position})
      : super(position: position, anchor: Anchor.center);
}

class WormPlayer extends Component with HasGameReference<WormsArenaGame> {
  static const int maxSegmentCount = 20000;
  static const int baseSegmentCount = 5;
  static const int _scorePerSegment = 2;
  static const String _headEmoji = '🦁';
  static const Color _lionBodyColor = Color(0xFFF59E0B);
  static final Map<int, ui.Paragraph> _emojiParagraphCache = {};

  final WormHeadAnchor head;
  double angle = 0;
  int segmentCount = baseSegmentCount;
  int score = 0;
  bool isDead = false;
  int _foodsEaten = 0;
  double _magnetTimer = 0;
  double _foodBoostTimer = 0;
  double _magnetWaveTime = 0;
  final Set<dynamic> _lockedMagnetFoods = {};
  final List<Vector2> pathHistory = [];
  List<Vector2> currentSegmentPositions = [];

  WormPlayer({required Vector2 startPosition})
      : head = WormHeadAnchor(position: startPosition);

  double get _targetCameraZoom {
    if (_foodsEaten < 100) {
      return 1.0;
    } else if (_foodsEaten < 3000) {
      final t = (_foodsEaten - 100) / 2900.0;
      return 0.85 - t * (0.85 - 0.58);
    } else {
      final t = ((_foodsEaten - 3000) / 3000.0).clamp(0.0, 1.0);
      return 0.58 - t * (0.58 - 0.45);
    }
  }

  int _computeSegmentCountFromScore(int currentScore) {
    final cappedScore = min(max(0, currentScore), 1500);
    final extraSegments = cappedScore ~/ _scorePerSegment;
    return min(maxSegmentCount, baseSegmentCount + extraSegments);
  }

  void _syncSegmentCountWithScore() {
    segmentCount = _computeSegmentCountFromScore(score);
  }

  double get _currentTurnSpeed {
    final extraSegments = max(0, segmentCount - 5);
    return max(14.5, 24.0 - (extraSegments * 0.04));
  }

  double get _bodyRadius {
    if (_foodsEaten <= 50) {
      return 8.5;
    } else if (_foodsEaten <= 150) {
      final t = (_foodsEaten - 50) / 100.0;
      return 8.5 + t * (12.0 - 8.5);
    } else if (_foodsEaten <= 1000) {
      final t = (_foodsEaten - 150) / 850.0;
      return 12.0 + t * (18.0 - 12.0);
    } else if (_foodsEaten <= 3000) {
      final t = ((_foodsEaten - 1000) / 2000.0).clamp(0.0, 1.0);
      return 18.0 + t * (28.0 - 18.0);
    } else {
      final t = ((_foodsEaten - 3000) / 2000.0).clamp(0.0, 1.0);
      return 28.0 + t * (55.0 - 28.0);
    }
  }

  double get _headRadius => _bodyRadius + 2.2;

  void _applyFoodConsumption(dynamic food) {
    if (food.effectType == FoodEffectType.magnet) {
      _magnetTimer = 10.0;
    } else if (food.effectType == FoodEffectType.boost) {
      _foodBoostTimer = 10.0;
    }
    food.removeFromParent();
    _foodsEaten += 1;
    final gainedScore = (food.growthValue as num).toInt();
    score = max(0, score + gainedScore);
    _syncSegmentCountWithScore();
    game.scoreNotifier.value = score;
    game.lengthNotifier.value = segmentCount;
  }

  void reset(Vector2 startPosition) {
    head.position = startPosition.clone();
    angle = 0;
    score = 0;
    _syncSegmentCountWithScore();
    isDead = false;
    _foodsEaten = 0;
    _magnetTimer = 0;
    _foodBoostTimer = 0;
    _magnetWaveTime = 0;
    _lockedMagnetFoods.clear();
    pathHistory.clear();
    for (int i = 0; i < 400; i++) {
      pathHistory.add(head.position.clone());
    }
    currentSegmentPositions = _sampleSegmentPositions();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(head);
    reset(head.position);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    if (_magnetTimer > 0) {
      _magnetTimer = max(0.0, _magnetTimer - dt);
      _magnetWaveTime += dt;
    } else {
      _lockedMagnetFoods.clear();
    }
    if (_foodBoostTimer > 0) {
      _foodBoostTimer = max(0.0, _foodBoostTimer - dt);
    }

    final desiredDir = game.targetDirection;
    if (desiredDir != null && desiredDir.length > 0) {
      final targetAngle = atan2(desiredDir.y, desiredDir.x);
      final diff = _normalizeAngle(targetAngle - angle);
      final maxTurnSpeed = _currentTurnSpeed;
      angle += diff.clamp(-maxTurnSpeed * dt, maxTurnSpeed * dt);
      angle = _normalizeAngle(angle);
    }

    final speed = _foodBoostTimer > 0
        ? WormsArenaGame.boostSpeed
        : WormsArenaGame.normalSpeed;
    final velocity = Vector2(cos(angle), sin(angle)) * speed;
    head.position += velocity * dt;

    final limit = WormsArenaGame.arenaRadius - WormsArenaGame.zoneEdgeInset - 12;
    if (head.position.x.abs() >= limit ||
        head.position.y.abs() >= limit ||
        _hitAnyBotBody()) {
      _die();
      return;
    }

    if (_magnetTimer > 0) {
      _pullNearbyFood(dt);
    }

    _checkFoodEating();

    pathHistory.insert(0, head.position.clone());
    final maxPoints =
        (segmentCount * WormsArenaGame.baseSegmentSpacing / 2).ceil() + 60;
    if (pathHistory.length > maxPoints) {
      pathHistory.removeRange(maxPoints, pathHistory.length);
    }

    currentSegmentPositions = _sampleSegmentPositions();
  }

  void _pullNearbyFood(double dt) {
    const magnetRadius = 230.0;
    const magnetRadiusSq = magnetRadius * magnetRadius;
    const pullSpeed = 350.0;
    const frontSpreadAngle = 0.72;
    const eatRadius = 24.0;
    final hx = head.position.x;
    final hy = head.position.y;
    final desiredDir = game.targetDirection;
    final aimAngle = (desiredDir != null && desiredDir.length > 0)
        ? atan2(desiredDir.y, desiredDir.x)
        : angle;

    _lockedMagnetFoods.removeWhere((f) => f.isRemoved);

    for (final food in List.of(_lockedMagnetFoods)) {
      if (food.isRemoved) {
        _lockedMagnetFoods.remove(food);
        continue;
      }
      final dx = hx - food.position.x;
      final dy = hy - food.position.y;
      final dist = sqrt(dx * dx + dy * dy);
      if (dist <= 0) continue;

      final reach = eatRadius + food.radius;
      if (dist <= reach) {
        _lockedMagnetFoods.remove(food);
        _applyFoodConsumption(food);
      } else {
        final step = min(dist, pullSpeed * dt);
        food.position.x += (dx / dist) * step;
        food.position.y += (dy / dist) * step;
      }
    }

    for (final food in game.foodSpawner.getFoodsNear(head.position, magnetRadius)) {
      if (food.isRemoved || _lockedMagnetFoods.contains(food)) continue;
      final toFoodX = food.position.x - hx;
      final toFoodY = food.position.y - hy;
      final distSq = toFoodX * toFoodX + toFoodY * toFoodY;
      if (distSq > 0 && distSq <= magnetRadiusSq) {
        final angleToFood = atan2(toFoodY, toFoodX);
        final angleDiff = _normalizeAngle(angleToFood - aimAngle).abs();
        if (angleDiff > frontSpreadAngle) continue;

        _lockedMagnetFoods.add(food);
        final dist = sqrt(distSq);
        final step = min(dist, pullSpeed * dt);
        final dx = hx - food.position.x;
        final dy = hy - food.position.y;
        food.position.x += (dx / dist) * step;
        food.position.y += (dy / dist) * step;
      }
    }
  }

  bool _hitAnyBotBody() {
    const hitDistSq = 23.0 * 23.0;
    final hx = head.position.x;
    final hy = head.position.y;

    for (final child in game.world.children) {
      if (child is! BotWorm) continue;
      final botSegments = child.sampleSegmentPositions();
      for (int i = 1; i < botSegments.length; i++) {
        final seg = botSegments[i];
        final dx = hx - seg.x;
        final dy = hy - seg.y;
        if (dx * dx + dy * dy < hitDistSq) {
          return true;
        }
      }
    }
    return false;
  }

  void _die() {
    isDead = true;
    _lockedMagnetFoods.clear();
    for (int i = 0; i < currentSegmentPositions.length; i += 2) {
      game.foodSpawner.spawnOneFood(
        exactPosition: currentSegmentPositions[i],
        customGrowth: 2,
        customColor: i % 4 == 0
            ? const Color(0xFF00F5D4)
            : const Color(0xFF00BBF9),
      );
    }
    game.gameOverNotifier.value = true;
  }

  void _checkFoodEating() {
    const eatRadius = 24.0;
    final hx = head.position.x;
    final hy = head.position.y;

    for (final food in game.foodSpawner.getFoodsNear(head.position, eatRadius + 16.0)) {
      if (food.isRemoved) continue;
      final reach = eatRadius + food.radius;
      final dx = hx - food.position.x;
      final dy = hy - food.position.y;
      if (dx * dx + dy * dy <= reach * reach) {
        _lockedMagnetFoods.remove(food);
        _applyFoodConsumption(food);
      }
    }
  }

  double _normalizeAngle(double a) {
    while (a > pi) {
      a -= 2 * pi;
    }
    while (a < -pi) {
      a += 2 * pi;
    }
    return a;
  }

  void _drawMagnetLines(Canvas canvas) {
    if (_magnetTimer <= 0) return;

    const waveCount = 3;
    const waveCycleSeconds = 1.45; // سرعة ثابتة ومبطّأة للموجات
    const minRadius = 24.0;
    const maxRadius = 155.0;
    const spreadAngle = 0.72; // موجة أمامية فقط حول اتجاه الرأس
    final hx = head.position.x;
    final hy = head.position.y;
    final fade = (_magnetTimer / 0.8).clamp(0.0, 1.0);

    for (int w = 0; w < waveCount; w++) {
      final progress = (((_magnetWaveTime / waveCycleSeconds) + (w / waveCount)) % 1.0);
      final radius = minRadius + progress * (maxRadius - minRadius);
      final envelope = sin(progress * pi);
      final alpha = (envelope * 0.82 * fade).clamp(0.0, 1.0);
      if (alpha <= 0.02) continue;

      final wavePaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * (0.65 + 0.35 * envelope)
        ..strokeCap = StrokeCap.round;

      final rect = Rect.fromCircle(center: Offset(hx, hy), radius: radius);
      canvas.drawArc(
        rect,
        angle - spreadAngle,
        spreadAngle * 2,
        false,
        wavePaint,
      );
    }
  }

  void _drawLionHead(Canvas canvas, Vector2 headPos, double headRadius) {
    canvas.save();
    canvas.translate(headPos.x, headPos.y);
    // في هذا النظام +X يمثل اتجاه الحركة للأمام، و-X يمثل الخلف (مكان الجذع)
    canvas.rotate(angle);

    final strokeW = max(1.4, headRadius * 0.11);
    final darkManePaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(-headRadius * 0.18, 0),
        headRadius * 1.65,
        const [
          Color(0xFF9A3412),
          Color(0xFF5C1D0C),
          Color(0xFF2B0D05),
        ],
      );
    final midManePaint = Paint()..color = const Color(0xFF7C2D12);
    final maneBorderPaint = Paint()
      ..color = const Color(0xFF270B03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeJoin = StrokeJoin.miter;

    // 1. طبقة اللبدة الخلفية الكثيفة بخصل حادة متداخلة للخلف (-X)
    const outerSpikes = 18;
    final outerMane = Path();
    for (int i = 0; i < outerSpikes * 2; i++) {
      final t = (i / (outerSpikes * 2)) * 2 * pi;
      final backBias = cos(t) < 0 ? 1.18 : 0.94;
      final r = headRadius * (i.isEven ? 1.54 : 1.24) * backBias;
      final px = cos(t) * r - headRadius * 0.20;
      final py = sin(t) * r * 1.04;
      if (i == 0) {
        outerMane.moveTo(px, py);
      } else {
        outerMane.lineTo(px, py);
      }
    }
    outerMane.close();
    canvas.drawPath(outerMane, darkManePaint);
    canvas.drawPath(outerMane, maneBorderPaint);

    // 2. طبقة لبدة متوسطة تعطي عمقاً وكثافة حول الوجه
    const innerSpikes = 14;
    final innerMane = Path();
    for (int i = 0; i < innerSpikes * 2; i++) {
      final t = (i / (innerSpikes * 2)) * 2 * pi;
      final r = headRadius * (i.isEven ? 1.32 : 1.10);
      final px = cos(t) * r - headRadius * 0.12;
      final py = sin(t) * r;
      if (i == 0) {
        innerMane.moveTo(px, py);
      } else {
        innerMane.lineTo(px, py);
      }
    }
    innerMane.close();
    canvas.drawPath(innerMane, midManePaint);

    // 3. الأذنان العريضتان الجادتان على الجانبين (±Y)
    final earPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(-headRadius * 0.35, -headRadius * 0.8),
        Offset(headRadius * 0.1, headRadius * 0.8),
        const [
          Color(0xFFB45309),
          Color(0xFF78350F),
        ],
      );
    final earOutline = Paint()
      ..color = const Color(0xFF270B03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 0.9;

    for (final side in [-1.0, 1.0]) {
      final earRect = Rect.fromCenter(
        center: Offset(-headRadius * 0.18, side * headRadius * 0.76),
        width: headRadius * 0.48,
        height: headRadius * 0.56,
      );
      canvas.drawOval(earRect, earPaint);
      canvas.drawOval(earRect, earOutline);
    }

    // 4. الجمجمة والوجه بتدرج لوني واقعي وتقسيمات عضلية للأمام (+X)
    final facePath = Path()
      ..moveTo(-headRadius * 0.68, -headRadius * 0.56)
      ..quadraticBezierTo(
        headRadius * 0.15,
        -headRadius * 0.92,
        headRadius * 0.76,
        -headRadius * 0.42,
      )
      ..quadraticBezierTo(
        headRadius * 0.96,
        0,
        headRadius * 0.76,
        headRadius * 0.42,
      )
      ..quadraticBezierTo(
        headRadius * 0.15,
        headRadius * 0.92,
        -headRadius * 0.68,
        headRadius * 0.56,
      )
      ..close();

    final facePaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(-headRadius * 0.6, 0),
        Offset(headRadius * 0.85, 0),
        const [
          Color(0xFF92400E),
          Color(0xFFD97706),
          Color(0xFFF59E0B),
        ],
      );
    canvas.drawPath(facePath, facePaint);
    canvas.drawPath(facePath, earOutline);

    // 5. جسر الأنف والكمامة العضلية الأمامية (+X)
    final bridgePaint = Paint()
      ..color = const Color(0xFFB45309)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.1, headRadius * 0.08);
    canvas.drawLine(
      Offset(headRadius * 0.18, -headRadius * 0.14),
      Offset(headRadius * 0.64, -headRadius * 0.09),
      bridgePaint,
    );
    canvas.drawLine(
      Offset(headRadius * 0.18, headRadius * 0.14),
      Offset(headRadius * 0.64, headRadius * 0.09),
      bridgePaint,
    );

    final muzzleRect = Rect.fromCenter(
      center: Offset(headRadius * 0.58, 0),
      width: headRadius * 0.58,
      height: headRadius * 0.76,
    );
    canvas.drawOval(
      muzzleRect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(headRadius * 0.58, 0),
          headRadius * 0.45,
          const [
            Color(0xFFEDD6A8),
            Color(0xFFC69C63),
          ],
        ),
    );
    canvas.drawOval(muzzleRect, earOutline);

    // 6. الأنف الداكن الحاد بمقدمة الكمامة
    final nosePath = Path()
      ..moveTo(headRadius * 0.80, -headRadius * 0.18)
      ..lineTo(headRadius * 0.86, 0)
      ..lineTo(headRadius * 0.80, headRadius * 0.18)
      ..lineTo(headRadius * 0.66, headRadius * 0.12)
      ..lineTo(headRadius * 0.66, -headRadius * 0.12)
      ..close();
    canvas.drawPath(nosePath, Paint()..color = const Color(0xFF1F0A04));

    // 7. خط الفك والشوارب الداكنة
    final jawLinePaint = Paint()
      ..color = const Color(0xFF270B03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, headRadius * 0.085)
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final jawPath = Path()
        ..moveTo(headRadius * 0.70, side * headRadius * 0.10)
        ..quadraticBezierTo(
          headRadius * 0.50,
          side * headRadius * 0.28,
          headRadius * 0.28,
          side * headRadius * 0.20,
        );
      canvas.drawPath(jawPath, jawLinePaint);

      // نقاط الشوارب على الكمامة
      for (int w = 0; w < 3; w++) {
        canvas.drawCircle(
          Offset(
            headRadius * (0.56 - w * 0.08),
            side * headRadius * (0.16 + w * 0.06),
          ),
          max(0.8, headRadius * 0.035),
          Paint()..color = const Color(0xFF270B03),
        );
      }
    }

    // 8. العيون الحادة والحواجب الغاضبة المتجهة للأمام
    final heavyBrowPaint = Paint()
      ..color = const Color(0xFF270B03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.8, headRadius * 0.14)
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final eyeCenter = Offset(headRadius * 0.26, side * headRadius * 0.40);
      final eyeShape = Rect.fromCenter(
        center: eyeCenter,
        width: headRadius * 0.26,
        height: headRadius * 0.20,
      );
      canvas.drawOval(eyeShape, Paint()..color = const Color(0xFFFDE68A));
      canvas.drawCircle(
        Offset(eyeCenter.dx + headRadius * 0.04, eyeCenter.dy),
        headRadius * 0.085,
        Paint()..color = const Color(0xFF090D16),
      );
      canvas.drawCircle(
        Offset(eyeCenter.dx + headRadius * 0.07, eyeCenter.dy - side * headRadius * 0.03),
        headRadius * 0.03,
        Paint()..color = Colors.white,
      );
      canvas.drawOval(eyeShape, earOutline);

      // حاجب حاد مائل نحو مركز الجبهة
      canvas.drawLine(
        Offset(headRadius * 0.44, side * headRadius * 0.24),
        Offset(headRadius * 0.06, side * headRadius * 0.52),
        heavyBrowPaint,
      );
    }

    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;
    _drawMagnetLines(canvas);
    final segmentPositions = currentSegmentPositions;
    final radius = _bodyRadius;
    final headRadius = _headRadius;

    if (segmentPositions.length > 1) {
      final bodyPath = Path()
        ..moveTo(segmentPositions[1].x, segmentPositions[1].y);
      for (int i = 2; i < segmentPositions.length; i++) {
        bodyPath.lineTo(segmentPositions[i].x, segmentPositions[i].y);
      }
      final bodyPaint = Paint()
        ..color = _lionBodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(bodyPath, bodyPaint);
    }

    if (segmentPositions.isNotEmpty) {
      _drawLionHead(canvas, segmentPositions[0], headRadius);
    }
  }

  List<Vector2> _sampleSegmentPositions() {
    final result = <Vector2>[head.position.clone()];
    if (pathHistory.isEmpty) return result;

    int currentIndex = 0;
    double accumulatedDist = 0;

    for (int seg = 1; seg < segmentCount; seg++) {
      final targetDist = seg * WormsArenaGame.baseSegmentSpacing;
      while (currentIndex < pathHistory.length - 1) {
        final p1 = pathHistory[currentIndex];
        final p2 = pathHistory[currentIndex + 1];
        final stepDist = p1.distanceTo(p2);

        if (accumulatedDist + stepDist >= targetDist) {
          final remain = targetDist - accumulatedDist;
          final t = stepDist == 0 ? 0.0 : (remain / stepDist).clamp(0.0, 1.0);
          result.add(p1 + (p2 - p1) * t);
          break;
        }
        accumulatedDist += stepDist;
        currentIndex++;
      }
      if (result.length <= seg) {
        result.add(pathHistory.last.clone());
      }
    }

    return result;
  }
}
