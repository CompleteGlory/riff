# search_screen_test.dart

Search and explore, driven by a fake `SearchCubit` that records what the screen
asked for.

- **Filters**: a chip filters and clears, Retry keeps the filter, and the chips
  follow a reload the cubit started by itself (it does on reconnect).
- **Searching**: Retry repeats the search. It used to load discover underneath
  the words still in the field.
- **Saved posts**: they stay on screen while fresh ones load, but never stand in
  for a filter, since they were saved without one.
- **Every state fits** in dark, on a small phone with large text, and in Arabic.

Photos never load here, so tiles show their placeholder.
