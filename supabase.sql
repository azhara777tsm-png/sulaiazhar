-- Run in the Supabase SQL Editor. The browser uses only the public anon key.
create extension if not exists pgcrypto;

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  prompt text not null unique,
  options text[] not null check (cardinality(options) = 4),
  correct_index smallint not null check (correct_index between 0 and 3),
  explanation text not null default '',
  topic text not null default 'english-vocabulary',
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.scores (
  id uuid primary key default gen_random_uuid(),
  nickname text not null check (char_length(nickname) between 2 and 18),
  score integer not null check (score between 0 and 90),
  best_streak smallint not null default 0 check (best_streak between 0 and 8),
  questions_total smallint not null default 8 check (questions_total = 8),
  topic text not null default 'english-vocabulary',
  created_at timestamptz not null default now()
);

alter table public.questions enable row level security;
alter table public.scores enable row level security;

drop policy if exists "Anyone can read active questions" on public.questions;
create policy "Anyone can read active questions"
  on public.questions for select to anon, authenticated using (active = true);

drop policy if exists "Anyone can read scores" on public.scores;
create policy "Anyone can read scores"
  on public.scores for select to anon, authenticated using (true);

drop policy if exists "Anyone can add a score" on public.scores;
create policy "Anyone can add a score"
  on public.scores for insert to anon, authenticated
  with check (
    char_length(trim(nickname)) between 2 and 18
    and score between 0 and 90
    and best_streak between 0 and 8
    and questions_total = 8
    and topic = 'english-vocabulary'
  );

grant select on public.questions to anon, authenticated;
grant select, insert on public.scores to anon, authenticated;

insert into public.questions (prompt, options, correct_index, explanation, topic) values
  ('What does ‘careful’ mean?', array['Осторожный', 'Скучный', 'Голодный', 'Громкий'], 0, 'Careful means taking care to avoid danger or mistakes.', 'english-vocabulary'),
  ('Choose the meaning of ‘improve’.', array['Забывать', 'Улучшать', 'Делиться', 'Сравнивать'], 1, 'To improve is to make something better.', 'english-vocabulary'),
  ('An ‘honest’ person is…', array['Ленивый', 'Честный', 'Сонный', 'Вежливый'], 1, 'Honest means truthful and sincere.', 'english-vocabulary'),
  ('What is a ‘journey’?', array['Путешествие', 'Встреча', 'Решение', 'Соревнование'], 0, 'A journey is travel from one place to another.', 'english-vocabulary'),
  ('The room is ‘crowded’. It is…', array['Пустая', 'Тёмная', 'Переполненная', 'Уютная'], 2, 'Crowded means full of people or things.', 'english-vocabulary'),
  ('What does ‘choose’ mean?', array['Выбирать', 'Объяснять', 'Обещать', 'Продолжать'], 0, 'To choose is to decide which thing you want.', 'english-vocabulary'),
  ('A ‘silent’ place is…', array['Тихое', 'Опасное', 'Дорогое', 'Чужое'], 0, 'Silent means making little or no sound.', 'english-vocabulary'),
  ('If you ‘borrow’ a book, you…', array['Покупаете её навсегда', 'Берёте её на время', 'Теряете её', 'Читаете вслух'], 1, 'To borrow means to take something temporarily and return it.', 'english-vocabulary'),
  ('Choose the meaning of ‘discover’.', array['Обнаружить', 'Закрыть', 'Запомнить', 'Обменять'], 0, 'To discover is to find or learn something for the first time.', 'english-vocabulary'),
  ('‘Enough’ means…', array['Слишком мало', 'Достаточно', 'Снова', 'Вместе'], 1, 'Enough means as much or as many as needed.', 'english-vocabulary'),
  ('What does ‘avoid’ mean?', array['Избегать', 'Приглашать', 'Собирать', 'Соглашаться'], 0, 'To avoid something is to stay away from it.', 'english-vocabulary'),
  ('If you ‘promise’ to help, you…', array['Отказываетесь', 'Обещаете помочь', 'Забываете о помощи', 'Просите помощи'], 1, 'A promise is a statement that you will do something.', 'english-vocabulary'),
  ('An ‘ancient’ building is…', array['Современное', 'Древнее', 'Высокое', 'Хрупкое'], 1, 'Ancient means belonging to a very distant past.', 'english-vocabulary'),
  ('The ‘surface’ of a lake is…', array['Дно', 'Берег', 'Поверхность', 'Течение'], 2, 'A surface is the outside or top layer of something.', 'english-vocabulary'),
  ('Choose the meaning of ‘quickly’.', array['Тихо', 'Быстро', 'Аккуратно', 'Редко'], 1, 'Quickly means at a fast speed.', 'english-vocabulary'),
  ('What is a ‘purpose’? ', array['Цель', 'Привычка', 'Спор', 'Место'], 0, 'A purpose is the reason for doing something.', 'english-vocabulary'),
  ('If prices ‘increase’, they…', array['Снижаются', 'Остаются', 'Растут', 'Исчезают'], 2, 'To increase means to become greater in amount or size.', 'english-vocabulary'),
  ('‘Perhaps’ is closest in meaning to…', array['Возможно', 'Обязательно', 'Никогда', 'Немедленно'], 0, 'Perhaps means possibly; it is not certain.', 'english-vocabulary'),
  ('What does ‘behave’ mean?', array['Вести себя', 'Переезжать', 'Рассматривать', 'Прятаться'], 0, 'To behave is to act or conduct yourself in a particular way.', 'english-vocabulary'),
  ('The ‘weather’ tells us about…', array['Погоду', 'Расписание', 'Новости', 'Одежду'], 0, 'Weather describes the conditions outside, such as rain or sunshine.', 'english-vocabulary'),
  ('Choose the meaning of ‘instead’.', array['Вместо этого', 'С самого начала', 'До сих пор', 'Например'], 0, 'Instead means as an alternative or replacement.', 'english-vocabulary'),
  ('To ‘repair’ a bicycle means to…', array['Сломать её', 'Починить её', 'Продать её', 'Покрасить её'], 1, 'To repair means to fix something that is damaged.', 'english-vocabulary'),
  ('‘Although’ connects ideas like…', array['Потому что', 'Хотя', 'Поэтому', 'Кроме того'], 1, 'Although introduces a contrast: ‘Although it was cold, we went out.’', 'english-vocabulary'),
  ('The opposite of ‘careful’ is…', array['Внимательный', 'Осторожный', 'Небрежный', 'Терпеливый'], 2, 'Careless means not paying enough attention.', 'english-vocabulary'),
  ('A cat’s ‘whiskers’ are…', array['Уши', 'Усы', 'Крылья', 'Лапы'], 1, 'Whiskers are the long, sensitive hairs around a cat’s face.', 'english-vocabulary'),
  ('What are a cat’s ‘paws’?', array['Лапы', 'Когти', 'Усы', 'Уши'], 0, 'Paws are an animal’s feet.', 'english-vocabulary'),
  ('When a relaxed cat ‘purrs’, it…', array['Мяукает', 'Мурлычет', 'Шипит', 'Прыгает'], 1, 'To purr is to make a soft, low, vibrating sound.', 'english-vocabulary'),
  ('A cat’s ‘fur’ is its…', array['Кожа', 'Перья', 'Шерсть', 'Чешуя'], 2, 'Fur is the soft hair covering an animal’s body.', 'english-vocabulary'),
  ('What is a cat’s ‘tail’?', array['Хвост', 'Спина', 'Живот', 'Лапа'], 0, 'A tail is the part extending from the back of an animal’s body.', 'english-vocabulary'),
  ('A sharp ‘claw’ is a…', array['Коготь', 'Ус', 'Крыло', 'Зуб'], 0, 'A claw is a sharp, curved nail on an animal’s foot.', 'english-vocabulary'),
  ('A young cat is called a ‘kitten’. It means…', array['Котёнок', 'Щенок', 'Кролик', 'Птенец'], 0, 'A kitten is a very young cat.', 'english-vocabulary'),
  ('A cat ‘shelter’ is a safe…', array['Магазин', 'Приют', 'Сад', 'Кухня'], 1, 'A shelter is a place that gives protection or a home to animals.', 'english-vocabulary'),
  ('To ‘adopt’ a shelter cat means to…', array['Покормить её один раз', 'Взять её в семью', 'Выгуливать её', 'Искать её'], 1, 'To adopt an animal is to take it into your home as a pet.', 'english-vocabulary'),
  ('A ‘curious’ kitten wants to…', array['Всё узнать', 'Всегда спать', 'Оставаться один', 'Быстро убежать'], 0, 'Curious means eager to know or learn about something.', 'english-vocabulary'),
  ('A ‘playful’ cat likes to…', array['Играть', 'Прятаться всё время', 'Сидеть неподвижно', 'Уходить'], 0, 'Playful means full of energy and ready to play.', 'english-vocabulary'),
  ('A ‘gentle’ cat is calm and…', array['Ласковая', 'Громкая', 'Опасная', 'Ленивая'], 0, 'Gentle means kind, soft, and careful.', 'english-vocabulary'),
  ('To ‘nap’ in a sunny spot means to…', array['Немного поспать', 'Быстро поесть', 'Громко мяукать', 'Бежать'], 0, 'A nap is a short sleep, usually during the day.', 'english-vocabulary'),
  ('A cat may ‘scratch’ a post. It will…', array['Царапать её', 'Спрятать её', 'Понюхать её', 'Уронить её'], 0, 'To scratch means to rub with claws or nails.', 'english-vocabulary'),
  ('When a kitten ‘chases’ a toy, it…', array['Гонится за ней', 'Рисует её', 'Строит её', 'Боится её'], 0, 'To chase means to run after someone or something.', 'english-vocabulary'),
  ('A warm blanket makes a bed feel ‘cozy’. It feels…', array['Уютно', 'Мокро', 'Громко', 'Опасно'], 0, 'Cozy means warm, comfortable, and pleasant.', 'english-vocabulary'),
  ('A ‘hungry’ kitten wants some…', array['Еды', 'Сна', 'Игрушек', 'Тишины'], 0, 'Hungry means needing or wanting food.', 'english-vocabulary'),
  ('An ‘affectionate’ cat shows…', array['Любовь и ласку', 'Страх и злость', 'Скуку и усталость', 'Скорость и силу'], 0, 'Affectionate means showing love or fondness.', 'english-vocabulary'),
  ('A small special snack for a cat is a ‘treat’. It means…', array['Лакомство', 'Расписание', 'Ошейник', 'Подушка'], 0, 'A treat is a small, enjoyable snack or reward.', 'english-vocabulary'),
  ('A cat eats from a ‘bowl’. It is a…', array['Миска', 'Коробка', 'Кровать', 'Дверца'], 0, 'A bowl is a round, open container used for food or water.', 'english-vocabulary'),
  ('A cat’s ‘collar’ is worn around its…', array['Шеи', 'Лапы', 'Хвоста', 'Живота'], 0, 'A collar is a band worn around an animal’s neck.', 'english-vocabulary'),
  ('To ‘pounce’ on a toy is to jump on it…', array['Внезапно', 'Медленно', 'Осторожно', 'Тихонько'], 0, 'To pounce is to jump suddenly onto something.', 'english-vocabulary'),
  ('To ‘rescue’ a lost kitten means to…', array['Спасти её', 'Оставить её', 'Разбудить её', 'Обогнать её'], 0, 'To rescue means to save someone from danger.', 'english-vocabulary'),
  ('A ‘mysterious’ shadow is hard to…', array['Понять', 'Нарисовать', 'Поймать', 'Измерить'], 0, 'Mysterious means strange or difficult to explain.', 'english-vocabulary'),
  ('To ‘glance’ at a kitten is to look at it…', array['Быстро', 'Весь день', 'С закрытыми глазами', 'Издалека всегда'], 0, 'A glance is a quick look.', 'english-vocabulary'),
  ('When a cat ‘wanders’ around the room, it…', array['Бродит без цели', 'Крепко спит', 'Ест быстро', 'Громко поёт'], 0, 'To wander means to move around without a fixed direction.', 'english-vocabulary'),
  ('To ‘snuggle’ with a kitten is to…', array['Уютно прижаться к ней', 'Убежать от неё', 'Разбудить её', 'Найти её'], 0, 'To snuggle means to settle close to someone for warmth or comfort.', 'english-vocabulary'),
  ('A sleepy cat may ‘yawn’. It will…', array['Зевать', 'Чихать', 'Прыгать', 'Шипеть'], 0, 'To yawn is to open your mouth wide when tired or bored.', 'english-vocabulary'),
  ('A kitten may ‘hide’ under a chair. It will…', array['Прятаться', 'Танцевать', 'Смеяться', 'Плавать'], 0, 'To hide means to stay somewhere others cannot easily see you.', 'english-vocabulary'),
  ('A cat may ‘wiggle’ its tail. It will…', array['Шевелить ею', 'Закрыть её', 'Потерять её', 'Уронить её'], 0, 'To wiggle means to move with short, quick movements.', 'english-vocabulary'),
  ('After a nap, a cat will ‘stretch’ its legs…', array['Потянуть', 'Спрятать', 'Покрасить', 'Облизать'], 0, 'To stretch is to extend your body or limbs.', 'english-vocabulary'),
  ('Cats ‘groom’ themselves by cleaning their…', array['Шерсть', 'Игрушки', 'Миски', 'Коробки'], 0, 'To groom means to clean and care for your appearance or fur.', 'english-vocabulary'),
  ('To ‘roam’ freely means to…', array['Свободно бродить', 'Глубоко спать', 'Громко мурлыкать', 'Быстро есть'], 0, 'To roam means to travel around freely.', 'english-vocabulary'),
  ('A ‘swift’ cat moves…', array['Быстро', 'Тяжело', 'Тихо всегда', 'Неохотно'], 0, 'Swift means fast or quick.', 'english-vocabulary'),
  ('A newborn kitten is very ‘tiny’. It is…', array['Крошечная', 'Огромная', 'Громкая', 'Старая'], 0, 'Tiny means very small.', 'english-vocabulary'),
  ('Knocking over a yarn ball can be playful ‘mischief’. It means…', array['Шалость', 'Ужин', 'Уборка', 'Путешествие'], 0, 'Mischief is playful trouble or slightly naughty behavior.', 'english-vocabulary'),
  ('To ‘snooze’ on a cushion means to…', array['Дремать', 'Скакать', 'Кричать', 'Искать'], 0, 'To snooze means to sleep lightly for a short time.', 'english-vocabulary'),
  ('‘Feline’ is another word for…', array['Кошачий', 'Птичий', 'Рыбий', 'Собачий'], 0, 'Feline means relating to cats or belonging to the cat family.', 'english-vocabulary'),
  ('A ‘scratching post’ is a place for a cat to…', array['Точить когти', 'Спать ночью', 'Пить воду', 'Прятать игрушки'], 0, 'A scratching post is a sturdy surface cats can scratch with their claws.', 'english-vocabulary'),
  ('A cat follows a ‘scent’ with its nose. It follows a…', array['Запах', 'Звук', 'Цвет', 'Свет'], 0, 'A scent is a particular smell.', 'english-vocabulary')
on conflict (prompt) do nothing;
