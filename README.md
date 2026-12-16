# GraphQL vs REST in Flutter

The same screens, the same data and the same UI, loaded over REST or GraphQL
with one switch. A debug log prints every request that reaches the network, so
you can see the difference instead of reading about it.

![Demo: the same screens over GraphQL and REST, with the debug log](docs/images/demo.gif)

## Why this repo

I built it to learn GraphQL in Flutter. The
[Rick and Morty API](https://rickandmortyapi.com/documentation) serves the
same data over REST and GraphQL, so both sit side by side here and you can
compare them in the same app.

A real app wouldn't switch between the two per request. It would use whichever
one each API offers. The switch is here only to make the comparison visible.

## What you'll see

Each screen shows a character's name, status and species, its last location
with that location's dimension, and episodes. REST returns the related
locations and episodes as links, so it needs more requests to fill one screen.

| Screen | REST | GraphQL |
|---|---|---|
| Characters list | 3 requests, in 2 round trips | 1 request |
| Character details | 3 requests, in 2 round trips | 1 request |

Compare these counts on a screen's first load. After that, GraphQL answers
from its cache, so it looks faster for a reason that isn't GraphQL itself (see
[Caching](#caching)).

## Where to look

Five files hold the whole lesson. Everything else is plain Flutter.

| File | What to notice |
|---|---|
| [graphql_api.dart](lib/core/network/graphql_api.dart) | The `graphql` package's client behind one `query` method. Every error becomes the same `AppException` that REST throws. |
| [api_client.dart](lib/core/network/api_client.dart) | The Dio client for REST, with the same shape: one `get` method and the same errors. |
| [characters_graphql_data_source.dart](lib/features/characters/data/datasources/characters_graphql_data_source.dart) | The two queries. Each asks for exactly the fields the screen shows, and the details query shares its place fields through a fragment. |
| [characters_rest_data_source.dart](lib/features/characters/data/datasources/characters_rest_data_source.dart) | REST building the same result from several requests. |
| [characters_providers.dart](lib/features/characters/characters_providers.dart) | The switch. It picks the data source; the repository and the UI never know which one they got. |

Both data sources implement one interface and return the same models, so the
rest of the app is identical for both.

## How REST catches up

A REST character holds only links to its location and episodes. Fetching them
one by one would mean dozens of requests per page. This API accepts several
ids in one call (`/api/episode/1,28`), so the REST data source:

1. Fetches the page of characters.
2. Collects the location ids and episode ids from all of them.
3. Fetches all the locations and all the episodes, in one request each, at the
   same time.
4. Combines everything into the same model the GraphQL query returns.

You can use the same batching in production when you only have REST. A
GraphQL schema that exposes those relations gives you the same result in one
query, and the server does the combining.

## Differences that bite

The same data doesn't always behave the same way over both:

- **A missing character.** REST answers `404`. GraphQL answers `200` with `character: null`. The GraphQL data source turns that null into the same error REST gives, so the UI can't tell them apart.
- **Ids.** REST sends them as numbers, GraphQL as strings. The models read both as text.
- **A rejected query.** GraphQL returns `400` with the reason inside an
  `errors` list in the body, not in the status code.
- **`__typename`.** The `graphql` client adds it to every object you ask for. Its cache needs it.
- **Limiting a list.** The list card shows only a character's first episode, but this schema's `episode` field takes no arguments, so the list query gets every episode of every character. REST fetches only the first one. GraphQL lets you choose the fields. Whether you can limit how many items come back depends on how the schema was designed.

## Caching

Only GraphQL is cached, because the cache is part of the GraphQL client and so
part of the lesson.

- The client keeps a **normalized** cache in memory: each object is stored
  once, keyed by its type and id (`Character:1`), not per request.
- Queries use `cacheFirst`: if the cache can answer, no request is sent. That
  is why going back to GraphQL in the demo prints nothing.
- Pull to refresh uses `networkOnly`: it skips the cache and writes the fresh
  result back into it. The pages loaded after a refresh skip the cache too, so
  one list never mixes fresh and cached pages.
- Nothing is saved to disk. The cache is empty every time the app starts.

REST can be cached too, by URL, using the cache headers the server sends. That
is an HTTP topic, so it stays out of this project.

## Not covered

Mutations and subscriptions: this API has neither. A mutation is the same
request with `mutation` instead of `query`, and when it returns an object with
its id, the normalized cache updates that object for every query watching it.

Error handling, state management with Riverpod, and tests are kept minimal on
purpose. They aren't the topic.

## History

The first version sent GraphQL through Dio as a plain `POST`, with no GraphQL
client at all. It's tagged as
[`graphql-over-dio`](../../tree/graphql-over-dio) if you want to see how
little a GraphQL request needs.

## Run it

Flutter 3.50.3.

```sh
flutter pub get
flutter run
```

Run in debug mode to see the request log in the console. Flip the switch in
the app bar to change sources.

## Stack

[graphql](https://pub.dev/packages/graphql) ·
[dio](https://pub.dev/packages/dio) ·
[flutter_riverpod](https://pub.dev/packages/flutter_riverpod) ·
[cached_network_image](https://pub.dev/packages/cached_network_image)
