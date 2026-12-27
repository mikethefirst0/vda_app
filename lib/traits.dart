part of 'main.dart';

const traitRows = [
  [
    'Изоляция',
    'Пробую безопасный контакт',
    'Запугивание',
    'Говорю о страхе без давления',
  ],
  [
    'Поиск одобрения',
    'Сверяюсь со своими ценностями',
    'Отгораживание',
    'Впускаю людей постепенно',
  ],
  [
    'Страх критики',
    'Различаю отзыв и угрозу',
    'Унижение другого',
    'Выражаю гнев без нападения',
  ],
  [
    'Привычная зависимость',
    'Выбираю устойчивые отношения',
    'Отвержение первым',
    'Утешаю уязвимую часть себя',
  ],
  [
    'Ощущение бессилия',
    'Ищу доступный мне выбор',
    'Подавление другого',
    'Уважаю чужой выбор',
  ],
  [
    'Ответственность за всех',
    'Разделяю задачи',
    'Уход от ответственности',
    'Замечаю последствия своих действий',
  ],
  [
    'Вина за отказ',
    'Разрешаю себе сказать нет',
    'Давление на чужие границы',
    'Принимаю отказ',
  ],
  [
    'Тяга к драме',
    'Замечаю спокойные радости',
    'Эмоциональное онемение',
    'Даю место переживаниям',
  ],
  [
    'Спасательство',
    'Спрашиваю, нужна ли помощь',
    'Презрение к уязвимости',
    'Учусь сочувствию',
  ],
  [
    'Спрятанные чувства',
    'Называю своё переживание',
    'Отрицание боли',
    'Признаю прошлые потери',
  ],
  [
    'Суровый внутренний суд',
    'Говорю с собой бережно',
    'Непосильная роль спасателя',
    'Отпускаю детскую ответственность за семью',
  ],
  [
    'Страх расставания',
    'Учусь опираться на себя',
    'Дистанция вместо близости',
    'Учусь просить поддержки',
  ],
  [
    'Усвоенные семейные реакции',
    'Замечаю знакомые сценарии',
    'Отрицание влияния семьи',
    'Исследую семейную историю',
  ],
  [
    'Автоматическая реакция',
    'Делаю паузу перед выбором',
    'Уверенность, что я совсем другой',
    'Проверяю поведение на конкретных примерах',
  ],
];

/// English leaf words for the tree of supports: app-authored paraphrases in
/// the same order as [traitRows] (trait, support, other trait, other support).
const traitRowsEn = [
  [
    'Isolation',
    'I try safe contact',
    'Intimidation',
    'I speak about fear without pressure',
  ],
  [
    'Seeking approval',
    'I check in with my values',
    'Walling off',
    'I let people in gradually',
  ],
  [
    'Fear of criticism',
    'I tell feedback from threat',
    'Humiliating others',
    'I express anger without attacking',
  ],
  [
    'Familiar dependency',
    'I choose stable relationships',
    'Rejecting first',
    'I comfort my vulnerable part',
  ],
  [
    'Feeling powerless',
    'I look for the choice I have',
    'Pushing others down',
    "I respect others' choices",
  ],
  [
    'Responsible for all',
    'I share out the tasks',
    'Avoiding responsibility',
    'I notice what my actions cause',
  ],
  [
    'Guilt for saying no',
    'I allow myself to say no',
    "Pushing others' boundaries",
    'I accept a no',
  ],
  [
    'Craving drama',
    'I notice quiet joys',
    'Emotional numbness',
    'I make room for feelings',
  ],
  [
    'Rescuing',
    'I ask whether help is wanted',
    'Contempt for weakness',
    'I learn compassion',
  ],
  [
    'Hidden feelings',
    'I name what I feel',
    'Denying the pain',
    'I acknowledge past losses',
  ],
  [
    'Harsh inner judge',
    'I speak to myself kindly',
    'Impossible rescuer role',
    'I release my childhood role',
  ],
  [
    'Fear of parting',
    'I learn to lean on myself',
    'Distance instead of closeness',
    'I learn to ask for support',
  ],
  [
    'Family reactions learned',
    'I notice familiar patterns',
    "Denying the family's impact",
    'I explore my family history',
  ],
  [
    'Automatic reaction',
    'I pause before choosing',
    'Sure I am nothing like them',
    'I check my behaviour on facts',
  ],
];

/// Leaf words in the current UI language.
List<String> traitWords(int i) =>
    effectiveLocale().languageCode == 'en' ? traitRowsEn[i] : traitRows[i];
void traits() {
  const rows = traitRows;
  page(
    '14 черт',
    () => list([
      const Text(
        'Авторские ориентиры для размышления, не официальный перевод. Полный текст доступен в таблице РКО.',
      ),
      for (final (i, r) in rows.indexed)
        Card(
          child: ExpansionTile(
            title: Text('${i + 1}. ${r[0]}'),
            subtitle: Text('Оборотная сторона: ${r[1]}'),
            children: [
              ListTile(
                title: Text('Другой список: ${r[2]}'),
                subtitle: Text('Оборотная сторона: ${r[3]}'),
              ),
            ],
          ),
        ),
    ]),
  );
}
