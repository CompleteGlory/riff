# reels_screen_test

Reels in every state: none yet (which used to spin for ever), failed, playing,
a video the phone can't decode, a reel that is only a link, and the author's
follow button for each follow state.

Also covered:

- a reel pauses when its tab or page is out of sight. Tabs stay mounted, so it
  used to go on playing, sound and all, behind the feed;
- a like the server refuses goes back to the old count and says so.

`_Player` stands in for the video plugin: it "plays" anything whose address
doesn't contain `broken`, and records which videos are playing. Each test ends
by taking the page down, because a reel keeps a position timer running.
