create table orders (
  id          bigint generated always as identity primary key,
  customer_id bigint not null references customers,
  status      text not null default 'new',
  ordered_at  timestamptz not null default now()
);
