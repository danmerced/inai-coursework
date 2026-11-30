enum Difficulty {
  recruit(
    label: 'РЕКРУТ',
    subtitle: 'Спокойный темп, базовый ИИ',
    reactionSpeed: 2.2,
    fireRateMultiplier: 0.75,
    dodgeChance: 0.25,
    shieldChance: 0.15,
    enemyMaxHp: 90,
  ),
  veteran(
    label: 'ВЕТЕРАН',
    subtitle: 'Активные уклонения и щиты',
    reactionSpeed: 3.4,
    fireRateMultiplier: 1.0,
    dodgeChance: 0.55,
    shieldChance: 0.35,
    enemyMaxHp: 110,
  ),
  boss(
    label: 'КИБЕР-БОСС',
    subtitle: 'Агрессивный ИИ и фаза ярости',
    reactionSpeed: 4.8,
    fireRateMultiplier: 1.3,
    dodgeChance: 0.80,
    shieldChance: 0.55,
    enemyMaxHp: 140,
  );

  const Difficulty({
    required this.label,
    required this.subtitle,
    required this.reactionSpeed,
    required this.fireRateMultiplier,
    required this.dodgeChance,
    required this.shieldChance,
    required this.enemyMaxHp,
  });

  final String label;
  final String subtitle;
  final double reactionSpeed;
  final double fireRateMultiplier;
  final double dodgeChance;
  final double shieldChance;
  final double enemyMaxHp;
}
