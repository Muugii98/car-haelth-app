import 'dart:ui';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:flutter/material.dart';

String _dialogMessage = "Loading...";

enum ProgressDialogType { Normal, Download, Success, Error }

ProgressDialogType? _progressDialogType = ProgressDialogType.Normal;
double _progress = 0.0;

bool _isShowing = false;

Color secondaryColor = Color(0xffFFCC01);

// fat-app-ын хар ногоон + алтан dialog загвар (app-ын values.dart-ыг энд
// импортлох боломжгүй тул шууд бичив).
const Color _brandGreen = Color(0xff0e3f38);
const Color _brandGold = Color(0xffe8b84f);
const Color _brandDanger = Color(0xffFF8A8A);

class ProgressDialog {
  _MyDialog? _dialog;

  BuildContext? _buildContext, _context;

  ProgressDialog(
      BuildContext? buildContext, ProgressDialogType? progressDialogtype) {
    _buildContext = buildContext;
    _progressDialogType = progressDialogtype;
  }

  void setMessage(String mess) {
    _dialogMessage = mess;
  }

  void update({double? progress, String? message, String? type}) {
    if (_progressDialogType == ProgressDialogType.Download) {
      _progress = progress!;
    }

    if (type == 'success') {
      _progressDialogType = ProgressDialogType.Success;
    }
    if (type == 'error') {
      _progressDialogType = ProgressDialogType.Error;
    }

    _dialogMessage = message!;
    print('working until here');
    _dialog!.update();
  }

  bool isShowing() {
    return _isShowing;
  }

  void hide() {
    _isShowing = false;
    _progressDialogType = ProgressDialogType.Normal;
    Navigator.of(_context!).pop();
  }

  void show() {
    _dialog = new _MyDialog();
    _isShowing = true;

    showDialog<dynamic>(
      context: _buildContext!,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (BuildContext context) {
        _context = context;
        return Center(child: _dialog);
      },
    );
  }
}

// ignore: must_be_immutable
class _MyDialog extends StatefulWidget {
  var _dialog = new _MyDialogState();

  update() {
    print('dialog update');
    _dialog.changeState();
  }

  @override
  // ignore: must_be_immutable
  State<StatefulWidget> createState() {
    return _dialog;
  }
}

class _MyDialogState extends State<_MyDialog> {
  changeState() {
    if (this.mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    super.dispose();
    _isShowing = false;
  }

  /// Апп-ын хар ногоон dialog загвартай (fat-app BrandDialog) төвд байрлах карт.
  Widget _card({required Widget icon, required Color color}) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            constraints: BoxConstraints(minWidth: 160, maxWidth: 260),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  _brandGreen.withValues(alpha: 0.28)
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                icon,
                SizedBox(height: 14.0),
                Text(
                  _dialogMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: color,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? drawMsgContent() {
    if (_progressDialogType == ProgressDialogType.Normal) {
      return _card(
        icon: LoadingAnimationWidget.dotsTriangle(size: 44, color: _brandGold),
        color: Colors.white,
      );
    }

    if (_progressDialogType == ProgressDialogType.Success) {
      return _card(
        icon: Icon(Icons.check_circle_rounded, size: 46, color: _brandGold),
        color: Colors.white,
      );
    }

    if (_progressDialogType == ProgressDialogType.Error) {
      return _card(
        icon: Icon(Icons.error_outline_rounded, size: 46, color: _brandDanger),
        color: _brandDanger,
      );
    }

    if (_progressDialogType == ProgressDialogType.Download) {
      return Stack(
        children: <Widget>[
          Positioned(
            child: Text(_dialogMessage,
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w500)),
            top: 25.0,
          ),
          Positioned(
            child: Text("$_progress/100",
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w400)),
            bottom: 15.0,
            right: 15.0,
          ),
        ],
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
        data: Theme.of(context)
            .copyWith(dialogBackgroundColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: drawMsgContent(),
        ));
  }
}
