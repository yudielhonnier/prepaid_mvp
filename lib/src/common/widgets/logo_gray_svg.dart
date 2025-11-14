import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LogoSvg extends StatelessWidget {
  const LogoSvg({super.key});

  @override
  Widget build(BuildContext context) {
    const String assetName = 'assets/images/b-prepayd_gray-burgundy-logo.svg';
    final Widget svg = SvgPicture.asset(assetName, semanticsLabel: 'Bprepaid');

    return svg;
  }
}
