# gooner-scripts

Little helper scripts for Gooner, the home media server (Zorin OS + Jellyfin).

**A vibe-coded project.**
- Prompter and idea guy: Todd Brennan (KK7PNW, "Disco")
- Conductor and engineer: Hark

## sort_incoming.py (`sortit`)

Sorts finished downloads out of `Incoming` into the Jellyfin libraries:
- Movies go to `Video/Media/Movies`, music to `MusicBooks/Music`
- Shows a preview first. Nothing moves or gets deleted until you type `y`
- Leaves TV shows, unknown files and in-progress downloads alone
- Skips movies the Samsung TV can't play (x265/HEVC, AV1, VP9, 10-bit, HDR, 4K) and marks them WRONG FORMAT
- Gives a heads-up on low-resolution files (under 720p, DVDRip, XviD)

Run it with `sortit` in a terminal, then refresh Jellyfin.

To protect private folders, list them in `SI_NEVER` (comma-separated), e.g. in `~/.bashrc`:

```bash
export SI_NEVER="myvault,otherfolder"
```

Paths can be changed with `SI_INCOMING`, `SI_MOVIES` and `SI_MUSIC`.

## fixit

Converts movies the Samsung TV can't play (HEVC/x265, AV1, VP9, 10-bit, HDR, bigger than 1080p) to H.264 1080p.
`fixit` works on Incoming, `fixit library` on the Movies library. Preview first, then `y`.

## nightshift.sh

The overnight helper. Cron starts it at midnight:
- Does nothing if Incoming is empty
- Runs fixit, but starts no new movie after 7 AM
- Then runs sortit to move movies and music into the libraries
- Grabs YouTube links you saved during the day with `grablater LINK`
- Updates yt-dlp so grab keeps working
- Skips converting when the drive has under 50 GB free
- Cleans up half-finished `.part.mkv` files from a crash
- Writes a log; type `nightlog` in the morning to read it

Jellyfin's own library scan picks up the new files at 6:30 AM.

## grab.sh (`grab`)

Saves a YouTube video or playlist into Jellyfin as a TV-safe H.264 mp4. `grab -m` saves audio only.

## License

MIT. See `LICENSE`.
