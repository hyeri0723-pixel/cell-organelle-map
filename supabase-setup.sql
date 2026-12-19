-- Supabase > SQL Editor 에 통째로 붙여넣고 Run 을 누르세요.

create table if not exists cm_groups (
  code text primary key,
  name text not null default '',
  members text not null default '',
  placements jsonb not null default '{"animal":{},"plant":{}}',
  updated_by text,
  updated_at timestamptz default now(),
  created_at timestamptz default now()
);

create table if not exists cm_cards (
  group_code text not null references cm_groups(code) on delete cascade,
  org text not null,
  data jsonb not null default '{}',
  updated_by text,
  updated_at timestamptz default now(),
  primary key (group_code, org)
);

alter table cm_groups enable row level security;
alter table cm_cards enable row level security;

drop policy if exists "cm_groups_all" on cm_groups;
drop policy if exists "cm_cards_all" on cm_cards;
create policy "cm_groups_all" on cm_groups for all to anon using (true) with check (true);
create policy "cm_cards_all" on cm_cards for all to anon using (true) with check (true);

-- 실시간 공유 켜기 (삭제 이벤트에 키 값이 포함되도록 replica identity 설정)
alter table cm_groups replica identity full;
alter table cm_cards replica identity full;
alter publication supabase_realtime add table cm_groups;
alter publication supabase_realtime add table cm_cards;
