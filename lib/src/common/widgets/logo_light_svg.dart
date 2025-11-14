import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LogoLightSvg extends StatelessWidget {
  const LogoLightSvg({super.key});

  @override
  Widget build(BuildContext context) {
    const String assetName = 'assets/images/light-mode-logo-edited.svg';
    final Widget svg = SvgPicture.asset(assetName, semanticsLabel: 'Bprepaid');

    return svg;
  }
}
