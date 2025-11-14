import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LogoDarkSvg extends StatelessWidget {
  const LogoDarkSvg({super.key});

  @override
  Widget build(BuildContext context) {
    const String assetName = 'assets/images/b-prepayd_multi-color-logo.svg';
    final Widget svg = SvgPicture.asset(assetName, semanticsLabel: 'Bprepaid');

    return svg;
  }
}
