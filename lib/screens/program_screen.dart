import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class ProgramStage {
  final int stageNumber;
  final String title;
  final String target;
  final String description;
  final String safetyTips;
  final bool isTimerBased;

  const ProgramStage({
    required this.stageNumber,
    required this.title,
    required this.target,
    required this.description,
    required this.safetyTips,
    required this.isTimerBased,
  });
}

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key});

  static const List<ProgramStage> stages = [
    ProgramStage(
      stageNumber: 1,
      title: 'Пассивный вис',
      target: '3 подхода по 30 секунд',
      description: 'Вис на прямых руках, плечи расслаблены, ноги скрещены. Укрепляет кисти, сухожилия и связки плечевого пояса.',
      safetyTips: 'Не спрыгивайте резко с перекладины, опускайтесь на носки. Если пальцы разжимаются — сразу прекращайте.',
      isTimerBased: true,
    ),
    ProgramStage(
      stageNumber: 2,
      title: 'Активный вис',
      target: '3 подхода по 15–20 секунд',
      description: 'Из пассивного виса напрягите спину: сведите лопатки вниз и к позвоночнику, отодвигая плечи от ушей. Руки остаются прямыми.',
      safetyTips: 'Ключевое упражнение для включения широчайших мышц. Если возникает щелчок или резкая боль в плече — вернитесь к ступени 1.',
      isTimerBased: true,
    ),
    ProgramStage(
      stageNumber: 3,
      title: 'Негативные подтягивания',
      target: '3 подхода по 5 повторений',
      description: 'Запрыгните или поднимитесь с подставки в верхнюю точку (подбородок над перекладиной) и медленно опускайтесь за 3–5 секунд.',
      safetyTips: 'Контролируйте спуск до самого низа, не падайте в конце. Отдых между подходами не менее 2 минут.',
      isTimerBased: false,
    ),
    ProgramStage(
      stageNumber: 4,
      title: 'Австралийские подтягивания',
      target: '3 подхода по 10 повторений',
      description: 'Подтягивания в горизонтальном наклоне под низкой перекладиной или кольцами (пятки на полу, тело ровной планкой).',
      safetyTips: 'Чем вертикальнее тело — тем легче. Начинайте под углом 45 градусов.',
      isTimerBased: false,
    ),
    ProgramStage(
      stageNumber: 5,
      title: 'Подтягивания с резинкой',
      target: '3 подхода по 5 повторений',
      description: 'Фитнес-резинка (эспандер) крепится на турник и надевается под колено или стопу, помогая пройти нижнюю мёртвую точку.',
      safetyTips: 'Подбирайте толщину резинки так, чтобы последние 2 повторения давались с заметным усилием.',
      isTimerBased: false,
    ),
    ProgramStage(
      stageNumber: 6,
      title: 'Первое самостоятельное подтягивание!',
      target: '1–3 чистых подтягивания',
      description: 'Полный вис → сведение лопаток → мощная тяга грудью к перекладине → подбородок над грифом.',
      safetyTips: 'Без рывков ногами («киппинга»). Чистое движение бережёт плечи и локти.',
      isTimerBased: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          children: [
            const Text(
              'ПРОГРАММА С НУЛЯ',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '6 ступеней к первому уверенному подтягиванию',
              style: TextStyle(fontSize: 16, color: Colors.white54),
            ),
            const SizedBox(height: 20),

            // Карточка предостережения
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.prep.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.prep),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.health_and_safety, color: AppTheme.prep, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Правило безопасности: при боли в суставах плеч, локтей или груди немедленно прекратите тренировку. Прогресс строится без фанатизма.',
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            ...stages.map((st) {
              return Card(
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppTheme.hang,
                            child: Text(
                              '${st.stageNumber}',
                              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              st.title,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.hang.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Цель: ${st.target}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.hang),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(st.description, style: const TextStyle(fontSize: 15, color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text(
                        '💡 Внимание: ${st.safetyTips}',
                        style: const TextStyle(fontSize: 13, color: Colors.white54, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
