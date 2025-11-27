import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

enum LoadingState { idle, loading, success, error }

class AnimatedLoadingButton extends StatefulWidget {
  final AnimatedLoadingButtonController controller;

  /// The callback that is called when the button is tapped or otherwise activated.
  final VoidCallback onPressed;

  /// The button's label
  final Widget child;

  /// The primary color of the button
  final Color? color;

  /// The vertical extent of the button.
  final double height;

  /// The horiztonal extent of the button.
  final double? width;

  /// The size of the CircularProgressIndicator
  final double loaderSize;

  /// The stroke width of the CircularProgressIndicator
  final double loaderStrokeWidth;

  /// Whether to trigger the animation on the tap event
  final bool animateOnTap;

  /// The color of the static icons
  final Color valueColor;

  /// The curve of the shrink animation
  final Curve curve;

  /// The radius of the button border
  final double borderRadius;

  /// The duration of the button animation
  final Duration duration;

  /// The elevation of the raised button
  final double elevation;

  /// The color of the button when it is in the error state
  final Color errorColor;

  /// The color of the button when it is in the success state
  final Color successColor;

  /// The color of the button when it is disabled
  final Color disabledColor;

  Duration get _borderDuration {
    return Duration(milliseconds: (duration.inMilliseconds / 2).round());
  }

  const AnimatedLoadingButton(
      {super.key,
      required this.controller,
      required this.onPressed,
      required this.child,
      this.color,
      this.height = 50,
      this.width = double.infinity,
      this.loaderSize = 25.0,
      this.loaderStrokeWidth = 3.0,
      this.animateOnTap = true,
      this.valueColor = Colors.white,
      this.borderRadius = 35,
      this.elevation = 1,
      this.duration = const Duration(milliseconds: 500),
      this.curve = Curves.easeInOutCirc,
      this.errorColor = Colors.red,
      this.successColor = Colors.green,
      this.disabledColor = Colors.grey});

  @override
  State<StatefulWidget> createState() => AnimatedLoadingButtonState();
}

class AnimatedLoadingButtonState extends State<AnimatedLoadingButton> with TickerProviderStateMixin {
  late AnimationController _buttonController;
  late AnimationController _borderController;
  late AnimationController _checkButtonController;

  late Animation<double> _squeezeAnimation;
  late Animation _bounceAnimation;
  late Animation _borderAnimation;

  double? _maxButtonWidth;

  final _state = BehaviorSubject<LoadingState>.seeded(LoadingState.idle);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final check = Container(
        alignment: FractionalOffset.center,
        decoration: BoxDecoration(
          color: widget.successColor ?? theme.primaryColor,
          borderRadius: BorderRadius.all(Radius.circular(_bounceAnimation.value / 2)),
        ),
        width: _bounceAnimation.value,
        height: _bounceAnimation.value,
        child: _bounceAnimation.value > 20
            ? Icon(
                Icons.check,
                color: widget.valueColor,
              )
            : null);

    final cross = Container(
        alignment: FractionalOffset.center,
        decoration: BoxDecoration(
          color: widget.errorColor,
          borderRadius: BorderRadius.all(Radius.circular(_bounceAnimation.value / 2)),
        ),
        width: _bounceAnimation.value,
        height: _bounceAnimation.value,
        child: _bounceAnimation.value > 20
            ? Icon(
                Icons.close,
                color: widget.valueColor,
              )
            : null);

    final loader = SizedBox(
        height: widget.loaderSize,
        width: widget.loaderSize,
        child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(widget.valueColor), strokeWidth: widget.loaderStrokeWidth));

    final childStream = StreamBuilder(
      stream: _state,
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        return AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: snapshot.data == LoadingState.loading ? loader : widget.child);
      },
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (_maxButtonWidth == null) {
          _maxButtonWidth = widget.width == double.infinity ? constraints.maxWidth : widget.width;

          _squeezeAnimation = Tween<double>(begin: _maxButtonWidth!, end: widget.height)
              .animate(CurvedAnimation(parent: _buttonController, curve: widget.curve));

          _squeezeAnimation.addStatusListener((state) {
            if (state == AnimationStatus.completed && widget.animateOnTap) {
              widget.onPressed();
            }
          });
        }

        final btn = ElevatedButton(
            style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                  minimumSize: WidgetStateProperty.all(Size(_squeezeAnimation.value, widget.height)),
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: _borderAnimation.value)),
                  padding: WidgetStateProperty.all(EdgeInsets.zero),
                ),
            onPressed: _btnPressed,
            child: childStream);

        return SizedBox(
            height: widget.height,
            child: SizedBox(
              width: _squeezeAnimation.value,
              height: widget.height,
              child: Center(
                  child: _state.value == LoadingState.error
                      ? cross
                      : _state.value == LoadingState.success
                          ? check
                          : btn),
            ));
      },
    );
  }

  @override
  void initState() {
    super.initState();

    _buttonController = AnimationController(duration: widget.duration, vsync: this);
    _checkButtonController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    _borderController = AnimationController(duration: widget._borderDuration, vsync: this);

    _bounceAnimation = Tween<double>(begin: 0, end: widget.height)
        .animate(CurvedAnimation(parent: _checkButtonController, curve: Curves.elasticOut));
    _bounceAnimation.addListener(() {
      setState(() {});
    });

    _squeezeAnimation = Tween<double>(begin: 1.0, end: widget.height)
        .animate(CurvedAnimation(parent: _buttonController, curve: widget.curve));

    _squeezeAnimation.addListener(() {
      setState(() {});
    });

    _borderAnimation =
        BorderRadiusTween(begin: BorderRadius.circular(widget.borderRadius), end: BorderRadius.circular(widget.height))
            .animate(_borderController);

    _borderAnimation.addListener(() {
      setState(() {});
    });

    widget.controller._addListeners(_start, _stop, _success, _error, _reset);
  }

  @override
  void dispose() {
    _buttonController.dispose();
    _checkButtonController.dispose();
    _borderController.dispose();
    _state.close();
    super.dispose();
  }

  _btnPressed() async {
    if (_buttonController.isAnimating) return;

    if (widget.animateOnTap) {
      _start();
    } else {
      widget.onPressed();
    }
  }

  _start() {
    _state.sink.add(LoadingState.loading);
    _borderController.forward();
    _buttonController.forward();
  }

  _stop() {
    _state.sink.add(LoadingState.idle);
    _buttonController.reverse();
    _borderController.reverse();
  }

  _success() {
    _state.sink.add(LoadingState.success);
    _checkButtonController.forward();
  }

  _error() {
    _state.sink.add(LoadingState.error);
    _checkButtonController.forward();
  }

  _reset() {
    if (!_state.isClosed) {
      _state.sink.add(LoadingState.idle);
      _buttonController.reverse();
      _borderController.reverse();
      _checkButtonController.reset();
    }
  }
}

class AnimatedLoadingButtonController {
  late VoidCallback _startListener;
  late VoidCallback _stopListener;
  late VoidCallback _successListener;
  late VoidCallback _errorListener;
  late VoidCallback _resetListener;

  _addListeners(VoidCallback startListener, VoidCallback stopListener, VoidCallback successListener,
      VoidCallback errorListener, VoidCallback resetListener) {
    _startListener = startListener;
    _stopListener = stopListener;
    _successListener = successListener;
    _errorListener = errorListener;
    _resetListener = resetListener;
  }

  start() {
    _startListener();
  }

  stop() {
    _stopListener();
  }

  success() {
    _successListener();
  }

  error() {
    _errorListener();
  }

  reset() {
    _resetListener();
  }
}
