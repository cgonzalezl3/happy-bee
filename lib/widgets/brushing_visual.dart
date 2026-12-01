import 'package:flutter/material.dart';

import '../models/brushing_stage.dart';
import '../theme/app_theme.dart';

class BrushingVisual extends StatelessWidget {
  const BrushingVisual({super.key, required this.etapa});

  final BrushingStage etapa;

  static const _nombresZonas = [
    'Superior\nderecha',
    'Superior\nizquierda',
    'Inferior\nderecha',
    'Inferior\nizquierda',
    'Masticación',
    'Repaso\ngeneral',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.softYellow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          const Icon(Icons.face_rounded, size: 76, color: AppColors.honeyDark),
          const SizedBox(height: 4),
          const Icon(
            Icons.swap_horiz_rounded,
            size: 62,
            color: AppColors.honey,
          ),
          const Text(
            'Movimiento de barrido',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _nombresZonas.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) {
              final activa = index == etapa.indiceZona;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: activa ? AppColors.honey : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: activa ? AppColors.honeyDark : AppColors.outline,
                    width: activa ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    _nombresZonas[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: activa ? FontWeight.w800 : FontWeight.w500,
                      color: AppColors.ink,
                    ),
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
