import 'package:flutter/cupertino.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class LoaderFading extends StatelessWidget {
  const LoaderFading({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SpinKitThreeBounce(
      color: Color(0xFFF39C12),
      size: 20,
    );
  }
}