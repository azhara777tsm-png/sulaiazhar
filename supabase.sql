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
  ('The opposite of ‘careful’ is…', array['Внимательный', 'Осторожный', 'Небрежный', 'Терпеливый'], 2, 'Careless means not paying enough attention.', 'english-vocabulary')
on conflict (prompt) do nothing;
