import 'dart:async';
import 'dart:math' as math;

import 'package:flame/effects.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/board_event.dart';
import '../models/board_state.dart';
import '../models/carriage.dart';
import 'board_layout.dart';
import 'components/carriage_component.dart';
import 'components/lane_track_component.dart';
import 'components/tray_component.dart';
import 'components/unit_component.dart';
import 'unit_palette.dart';

/// Main Flame game world rendering the Carriage Dock, Waiting Tray,
/// and Multi-Lane Unit Queues with smooth animations, particles, and haptics.
class SortingGame extends FlameGame {
  SortingGame({
    required this.onLaneTapped,
    this.onBusyChanged,
    this.onEndStatusReached,
  });

  /// Called when the player taps an eligible lane (and input is unlocked).
  final void Function(int laneIndex) onLaneTapped;

  /// Notifies Riverpod/UI whether an animation sequence is currently playing.
  final void Function(bool isBusy)? onBusyChanged;

  /// Called after win/loss animations complete so overlays appear cleanly.
  final void Function(GameStatus status)? onEndStatusReached;

  final math.Random _rng = math.Random();

  BoardState? _state;
  BoardLayout? _layout;
  int _maxLaneDepth = 4;
  bool _isBusy = false;
  int _sequenceToken = 0;

  final Map<String, UnitComponent> _unitComponents = {};
  final Map<String, CarriageComponent> _carriageComponents = {};
  final List<LaneTrackComponent> _laneTracks = [];
  TrayComponent? _trayComponent;

  bool get isBusy => _isBusy;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await Flame.device.setPortraitUpOnly();
    if (_state != null && hasLayout) {
      _rebuildSceneFromState(_state!);
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded && _state != null && size.x > 0 && size.y > 0) {
      _rebuildSceneFromState(_state!);
    }
  }

  @override
  void render(Canvas canvas) {
    // Rich twilight workshop gradient backdrop.
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          UnitPalette.boardBackgroundTop,
          UnitPalette.boardBackgroundBottom,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Subtle carriage conveyor rail in the top dock.
    final layout = _layout;
    if (layout != null) {
      final railPaint = Paint()
        ..color = UnitPalette.trackRailColor
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(12, layout.dockRailY),
        Offset(size.x - 12, layout.dockRailY),
        railPaint,
      );
    }

    super.render(canvas);
  }

  /// Synchronizes the entire Flame scene immediately to [state]
  /// (used on level load, restart, and undo).
  void syncState(BoardState state, {bool resetDepth = false}) {
    _sequenceToken++;
    _setBusy(false);
    _state = state;
    if (resetDepth) {
      _maxLaneDepth = state.lanes.fold<int>(
        4,
        (maxLen, lane) => math.max(maxLen, lane.length),
      );
    }
    if (isLoaded && hasLayout) {
      _rebuildSceneFromState(state);
    }
  }

  /// Animates a [MoveResult] produced by `BoardController` while locking input
  /// until all hops, carriage slides, and staggered tray transfers finish.
  Future<void> playMoveResult(MoveResult result) async {
    if (!result.accepted) return;

    final previousState = _state;
    _state = result.state;

    if (!isLoaded || !hasLayout) return;

    // For Undo, rebuild cleanly with a light haptic tap.
    if (result.events.any((e) => e is MoveUndoneEvent)) {
      HapticFeedback.lightImpact();
      syncState(result.state);
      return;
    }

    final token = ++_sequenceToken;
    _setBusy(true);

    try {
      final events = result.events;
      var i = 0;

      while (i < events.length) {
        if (token != _sequenceToken) return;
        final event = events[i];

        if (event is UnitBoardToCarriageEvent) {
          HapticFeedback.lightImpact();
          await _animateBoardToCarriage(
            event,
            previousState: previousState,
            currentState: result.state,
            token: token,
          );
          i++;
        } else if (event is UnitBoardToTrayEvent) {
          HapticFeedback.lightImpact();
          await _animateBoardToTray(
            event,
            previousState: previousState,
            currentState: result.state,
            token: token,
          );
          i++;
        } else if (event is CarriageCompletedEvent) {
          HapticFeedback.mediumImpact();
          await _animateCarriageCompleted(event, token: token);
          i++;
        } else if (event is CarriageArrivedEvent) {
          await _animateCarriageArrived(
            event,
            currentState: result.state,
            token: token,
          );
          i++;
        } else if (event is UnitTrayToCarriageEvent) {
          // Batch consecutive tray->carriage transfers with staggered starts.
          final batch = <UnitTrayToCarriageEvent>[];
          while (i < events.length && events[i] is UnitTrayToCarriageEvent) {
            batch.add(events[i] as UnitTrayToCarriageEvent);
            i++;
          }
          await _animateTrayToCarriageBatch(batch, token: token);
        } else if (event is BoardShuffledEvent) {
          HapticFeedback.lightImpact();
          await _animateBoardShuffle(result.state, token: token);
          i++;
        } else if (event is TraySlotAddedEvent) {
          HapticFeedback.lightImpact();
          await _animateTrayExpanded(result.state, token: token);
          i++;
        } else if (event is GameWonEvent) {
          await _delay(0.12, token);
          if (token == _sequenceToken) {
            onEndStatusReached?.call(GameStatus.won);
          }
          i++;
        } else if (event is GameLostEvent) {
          await _delay(0.12, token);
          if (token == _sequenceToken) {
            onEndStatusReached?.call(GameStatus.lost);
          }
          i++;
        } else {
          i++;
        }
      }
    } finally {
      if (token == _sequenceToken) {
        _setBusy(false);
        if (isLoaded && hasLayout && _state != null) {
          _refreshInteractiveStates(_state!);
        }
      }
    }
  }

  void _setBusy(bool value) {
    if (_isBusy == value) return;
    _isBusy = value;
    onBusyChanged?.call(value);
  }

  void _handleUnitOrLaneTap(int laneIndex) {
    if (_isBusy) return;
    onLaneTapped(laneIndex);
  }

  BoardLayout _computeLayout(BoardState state) {
    final currentMax = state.lanes.fold<int>(
      _maxLaneDepth,
      (maxLen, lane) => math.max(maxLen, lane.length),
    );
    _maxLaneDepth = currentMax;

    return BoardLayout(
      screenSize: size,
      laneCount: state.lanes.length,
      maxLaneDepth: _maxLaneDepth,
      trayCapacity: state.trayCapacity,
      carriageCapacity: state.activeCarriage?.capacity ?? Carriage.defaultCapacity,
    );
  }

  void _rebuildSceneFromState(BoardState state) {
    final layout = _computeLayout(state);
    _layout = layout;

    // Clear existing dynamic components cleanly.
    for (final unit in _unitComponents.values) {
      unit.removeFromParent();
    }
    _unitComponents.clear();

    for (final carriage in _carriageComponents.values) {
      carriage.removeFromParent();
    }
    _carriageComponents.clear();

    for (final track in _laneTracks) {
      track.removeFromParent();
    }
    _laneTracks.clear();

    _trayComponent?.removeFromParent();
    _trayComponent = null;

    // 1) Waiting Tray
    final tray = TrayComponent(layout: layout);
    _trayComponent = tray;
    add(tray);

    // 2) Lane Tracks + Lane Units
    for (var laneIdx = 0; laneIdx < state.lanes.length; laneIdx++) {
      final lane = state.lanes[laneIdx];
      final track = LaneTrackComponent(
        laneIndex: laneIdx,
        layout: layout,
        onLaneTapped: _handleUnitOrLaneTap,
      )..updateLayout(layout, hasUnits: lane.isNotEmpty);
      _laneTracks.add(track);
      add(track);

      for (var pos = 0; pos < lane.length; pos++) {
        final unit = lane[pos];
        final isFront = pos == 0;
        final unitComp = UnitComponent(
          unit: unit,
          radius: layout.unitRadius,
          isFrontTappable: isFront,
          position: layout.laneUnitPosition(laneIdx, pos),
          priority: 20 + (lane.length - pos),
          onTapUnit: (_) => _handleUnitOrLaneTap(laneIdx),
        );
        _unitComponents[unit.id] = unitComp;
        add(unitComp);
      }
    }

    // 3) Waiting Tray Units
    for (var slotIdx = 0; slotIdx < state.traySlots.length; slotIdx++) {
      final unit = state.traySlots[slotIdx];
      if (unit == null) continue;
      final unitComp = UnitComponent(
        unit: unit,
        radius: layout.unitRadius * 0.92,
        isFrontTappable: false,
        position: layout.traySlotPosition(slotIdx),
        priority: 18,
        onTapUnit: (_) {},
      );
      _unitComponents[unit.id] = unitComp;
      add(unitComp);
    }

    // 4) Active & Upcoming Carriages
    final active = state.activeCarriage;
    if (active != null) {
      final activeComp = CarriageComponent(
        carriage: active,
        size: layout.activeCarriageSize,
        isActive: true,
        position: layout.activeCarriagePosition,
        priority: 8,
      )..setVisualFilledCount(active.loadedUnits.length);
      _carriageComponents[active.id] = activeComp;
      add(activeComp);

      for (var i = 0; i < active.loadedUnits.length; i++) {
        final seated = active.loadedUnits[i];
        final seatedComp = UnitComponent(
          unit: seated,
          radius: activeComp.slotRadius * 0.86,
          isFrontTappable: false,
          position: activeComp.slotWorldPosition(i),
          priority: 12,
          onTapUnit: (_) {},
        );
        _unitComponents[seated.id] = seatedComp;
        add(seatedComp);
      }
    }

    final previewCount = math.min(3, state.upcomingCarriages.length);
    for (var idx = 0; idx < previewCount; idx++) {
      final upcoming = state.upcomingCarriages[idx];
      final upcomingComp = CarriageComponent(
        carriage: upcoming,
        size: layout.upcomingCarriageSize,
        isActive: false,
        position: layout.upcomingCarriagePosition(idx),
        priority: 6,
      );
      _carriageComponents[upcoming.id] = upcomingComp;
      add(upcomingComp);
    }
  }

  Future<void> _animateBoardToCarriage(
    UnitBoardToCarriageEvent event, {
    required BoardState? previousState,
    required BoardState currentState,
    required int token,
  }) async {
    final layout = _layout!;
    final unitComp = _unitComponents[event.unit.id];
    final carriageComp = _carriageComponents[event.toCarriageId];
    if (unitComp == null || carriageComp == null) return;

    _slideLaneQueueForward(
      event.fromLaneIndex,
      previousState: previousState,
      movedUnitId: event.unit.id,
      layout: layout,
    );

    final targetPos = carriageComp.slotWorldPosition(event.toSlotIndex);
    final completer = Completer<void>();
    unitComp.priority = 100;
    unitComp.setFrontTappable(false);
    unitComp.updateMetrics(
      radius: carriageComp.slotRadius * 0.86,
      isFrontTappable: false,
    );
    unitComp.flyTo(
      targetPos,
      duration: 0.22,
      onLanded: () {
        HapticFeedback.lightImpact();
        unitComp.priority = 12;
        carriageComp.setVisualFilledCount(event.toSlotIndex + 1);
        if (!completer.isCompleted) completer.complete();
      },
    );

    await completer.future;
    if (token != _sequenceToken) return;
  }

  Future<void> _animateBoardToTray(
    UnitBoardToTrayEvent event, {
    required BoardState? previousState,
    required BoardState currentState,
    required int token,
  }) async {
    final layout = _layout!;
    final unitComp = _unitComponents[event.unit.id];
    if (unitComp == null) return;

    _slideLaneQueueForward(
      event.fromLaneIndex,
      previousState: previousState,
      movedUnitId: event.unit.id,
      layout: layout,
    );

    final targetPos = layout.traySlotPosition(event.toTraySlotIndex);
    final completer = Completer<void>();
    unitComp.priority = 100;
    unitComp.updateMetrics(
      radius: layout.unitRadius * 0.92,
      isFrontTappable: false,
    );
    unitComp.flyTo(
      targetPos,
      duration: 0.22,
      onLanded: () {
        HapticFeedback.lightImpact();
        unitComp.priority = 18;
        if (!completer.isCompleted) completer.complete();
      },
    );

    await completer.future;
    if (token != _sequenceToken) return;
  }

  Future<void> _animateCarriageCompleted(
    CarriageCompletedEvent event, {
    required int token,
  }) async {
    final layout = _layout!;
    final carriageComp = _carriageComponents.remove(event.carriage.id);
    if (carriageComp == null) return;

    // Celebratory particle burst at the docked carriage.
    add(carriageComp.createBurstParticles(_rng));

    final exitPos = layout.rightExitPosition;
    final completer = Completer<void>();

    // Move seated units together with the departing carriage.
    for (var i = 0; i < event.carriage.loadedUnits.length; i++) {
      final seated = event.carriage.loadedUnits[i];
      final seatedComp = _unitComponents.remove(seated.id);
      if (seatedComp != null) {
        final offset = carriageComp.slotLocalOffset(i);
        seatedComp.add(
          MoveEffect.to(
            exitPos + offset,
            EffectController(duration: 0.30, curve: Curves.easeInBack),
            onComplete: () => seatedComp.removeFromParent(),
          ),
        );
      }
    }

    carriageComp.departRight(
      exitPos,
      duration: 0.30,
      onComplete: () {
        carriageComp.removeFromParent();
        if (!completer.isCompleted) completer.complete();
      },
    );

    await completer.future;
    if (token != _sequenceToken) return;
  }

  Future<void> _animateCarriageArrived(
    CarriageArrivedEvent event, {
    required BoardState currentState,
    required int token,
  }) async {
    final layout = _layout!;
    var arrivedComp = _carriageComponents[event.carriage.id];
    if (arrivedComp == null) {
      arrivedComp = CarriageComponent(
        carriage: event.carriage,
        size: layout.upcomingCarriageSize,
        isActive: false,
        position: layout.leftSpawnPosition,
        priority: 8,
      );
      _carriageComponents[event.carriage.id] = arrivedComp;
      add(arrivedComp);
    }

    arrivedComp.setActive(true);
    arrivedComp.priority = 8;

    final completer = Completer<void>();
    arrivedComp.slideTo(
      layout.activeCarriagePosition,
      targetSize: layout.activeCarriageSize,
      duration: 0.26,
      onComplete: () {
        if (!completer.isCompleted) completer.complete();
      },
    );

    // Advance upcoming preview carriages along the left conveyor rail.
    // Find current index of arrived carriage in the original order using upcomingCarriages.
    final previewCount = math.min(3, currentState.upcomingCarriages.length);
    for (var idx = 0; idx < previewCount; idx++) {
      final upcoming = currentState.upcomingCarriages[idx];
      var comp = _carriageComponents[upcoming.id];
      if (comp == null) {
        comp = CarriageComponent(
          carriage: upcoming,
          size: layout.upcomingCarriageSize,
          isActive: false,
          position: layout.leftSpawnPosition,
          priority: 6,
        );
        _carriageComponents[upcoming.id] = comp;
        add(comp);
      }
      comp.slideTo(
        layout.upcomingCarriagePosition(idx),
        targetSize: layout.upcomingCarriageSize,
        duration: 0.26,
      );
    }

    await completer.future;
    if (token != _sequenceToken) return;
  }

  Future<void> _animateTrayToCarriageBatch(
    List<UnitTrayToCarriageEvent> batch, {
    required int token,
  }) async {
    final futures = <Future<void>>[];

    for (var idx = 0; idx < batch.length; idx++) {
      final event = batch[idx];
      futures.add(() async {
        if (idx > 0) {
          await _delay(0.09 * idx, token);
          if (token != _sequenceToken) return;
        }

        final unitComp = _unitComponents[event.unit.id];
        final carriageComp = _carriageComponents[event.toCarriageId];
        if (unitComp == null || carriageComp == null) return;

        final targetPos =
            carriageComp.slotWorldPosition(event.toCarriageSlotIndex);
        final completer = Completer<void>();

        unitComp.priority = 100 + idx;
        unitComp.updateMetrics(
          radius: carriageComp.slotRadius * 0.86,
          isFrontTappable: false,
        );
        unitComp.flyTo(
          targetPos,
          duration: 0.22,
          onLanded: () {
            HapticFeedback.lightImpact();
            unitComp.priority = 12;
            carriageComp.setVisualFilledCount(event.toCarriageSlotIndex + 1);
            if (!completer.isCompleted) completer.complete();
          },
        );

        await completer.future;
      }());
    }

    await Future.wait(futures);
  }

  Future<void> _animateBoardShuffle(
    BoardState state, {
    required int token,
  }) async {
    final layout = _layout!;
    final futures = <Future<void>>[];

    for (var laneIdx = 0; laneIdx < state.lanes.length; laneIdx++) {
      final lane = state.lanes[laneIdx];
      for (var pos = 0; pos < lane.length; pos++) {
        final unit = lane[pos];
        final comp = _unitComponents[unit.id];
        if (comp == null) continue;

        final isFront = pos == 0;
        comp.priority = 20 + (lane.length - pos);
        comp.updateMetrics(
          radius: layout.unitRadius,
          isFrontTappable: isFront,
        );
        comp.onTapUnit = (_) => _handleUnitOrLaneTap(laneIdx);

        final completer = Completer<void>();
        comp.flyTo(
          layout.laneUnitPosition(laneIdx, pos),
          duration: 0.24,
          onLanded: () {
            if (!completer.isCompleted) completer.complete();
          },
        );
        futures.add(completer.future);
      }
    }

    await Future.wait(futures);
    if (token != _sequenceToken) return;
  }

  Future<void> _animateTrayExpanded(
    BoardState state, {
    required int token,
  }) async {
    final layout = _computeLayout(state);
    _layout = layout;
    _trayComponent?.updateLayout(layout);

    for (var slotIdx = 0; slotIdx < state.traySlots.length; slotIdx++) {
      final unit = state.traySlots[slotIdx];
      if (unit == null) continue;
      final comp = _unitComponents[unit.id];
      if (comp != null) {
        comp.updateMetrics(
          radius: layout.unitRadius * 0.92,
          isFrontTappable: false,
        );
        comp.slideTo(layout.traySlotPosition(slotIdx), duration: 0.18);
      }
    }

    await _delay(0.18, token);
  }

  void _slideLaneQueueForward(
    int laneIndex, {
    required BoardState? previousState,
    required String movedUnitId,
    required BoardLayout layout,
  }) {
    final currentState = _state;
    if (currentState == null || laneIndex >= currentState.lanes.length) return;
    final updatedLane = currentState.lanes[laneIndex];

    for (var pos = 0; pos < updatedLane.length; pos++) {
      final unit = updatedLane[pos];
      if (unit.id == movedUnitId) continue;
      final comp = _unitComponents[unit.id];
      if (comp == null) continue;
      final isFront = pos == 0;
      comp.priority = 20 + (updatedLane.length - pos);
      comp.setFrontTappable(isFront);
      comp.slideTo(layout.laneUnitPosition(laneIndex, pos), duration: 0.16);
    }

    if (laneIndex < _laneTracks.length) {
      _laneTracks[laneIndex].updateLayout(
        layout,
        hasUnits: updatedLane.isNotEmpty,
      );
    }
  }

  void _refreshInteractiveStates(BoardState state) {
    for (var laneIdx = 0; laneIdx < state.lanes.length; laneIdx++) {
      final lane = state.lanes[laneIdx];
      for (var pos = 0; pos < lane.length; pos++) {
        final comp = _unitComponents[lane[pos].id];
        comp?.setFrontTappable(pos == 0);
        if (comp != null) {
          comp.onTapUnit = (_) => _handleUnitOrLaneTap(laneIdx);
        }
      }
      if (laneIdx < _laneTracks.length && _layout != null) {
        _laneTracks[laneIdx].updateLayout(
          _layout!,
          hasUnits: lane.isNotEmpty,
        );
      }
    }
  }

  Future<void> _delay(double seconds, int token) async {
    await Future<void>.delayed(
      Duration(milliseconds: (seconds * 1000).round()),
    );
    if (token != _sequenceToken) return;
  }
}
