# b-gres

A native macOS desktop Postgres client written in Blood (`0.0.23`).

![b-gres demo: connecting to a local database, browsing and sorting tables, and running a SQL query](docs/demo.webp)

## Local only

b-gres connects to databases on this laptop only. The host must be `localhost` or a
literal `127.x.x.x` address; `localhost` is mapped to `127.0.0.1` so DNS is never used.
Any other host is rejected before a network call. Connections use plain TCP
(`sslmode=disable`), application name `b-gres`, and a 5 second connect timeout.

## Run

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood run
```

## Dev database

```sh
sh dev/db.sh up      # start container b-gres-dev and load dev/seed.sql
sh dev/db.sh down    # remove the container
```

The container is `postgres:16-alpine`, published only on `127.0.0.1:54329`, with user
`bgres`, password `bgres`, and database `shop`. The seed has customers, products,
orders (600), order_items, a view, the `analytics` schema, NULLs, jsonb, timestamps,
and a table named `Weird "Name`.

## Tests

```sh
blood test                 # offline tests in db_tests.blood
BGRES_LIVE=1 blood test    # also runs db_live_tests.blood against the dev database
blood check
blood lint
```

Live tests are skipped (pass trivially) unless `BGRES_LIVE=1`.

## Limits

Blood is pre-alpha, and its crypto and TLS packages are unaudited. b-gres is for local
development databases, not remote or production servers. Result cells are sent as
text; non-UTF-8 bytes are replaced with U+FFFD.

Paging appends a table's primary key columns (in key order) as tie-breakers so pages
are stable. Views and tables without a primary key keep only the requested order, so
rows can shift between pages.

`run_sql` uses pg's `simple_query`, which buffers every row of a statement before
`max_rows` is applied, so a very large result can use a lot of memory.
