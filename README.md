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

## License

MIT. See `LICENSE`.
