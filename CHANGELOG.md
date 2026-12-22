# Changelog

What changed in Scaletta, newest first. Scaletta has no numbered release yet, so the changes are grouped by date.

## 2026-12-22

### Changed

- A piece is renamed on its title: `F2`, or a click on the title, puts the name in place to type over, and nothing below it moves. A note with no title above it still takes its new name in the line at the bottom.
- A version tag publishes the Windows zip as a GitHub release, and the README says how to install on Windows.

### Fixed

- On Windows, a terminal window no longer opens beside Scaletta.

## 2026-12-10

### Added

- A version number, 0.1.0 to begin with, shown at the end of Settings.
- On Windows, `check for updates` beside the version asks GitHub, when pressed and only then, whether a newer release is out, and offers to download it from the release page. On Linux a package does the updating.

### Changed

- Scaletta builds without the desktop portal, the first step towards Windows: there the open, save and folder dialogs are the system's own, light or dark follows the system, and the language follows the system's when Scaletta has it. Nothing changes on Linux. Each push now also builds and tests Scaletta on Windows and packs it into a zip that runs without installing anything.

### Fixed

- On Windows, notes kept their own line endings only on Linux: a save wrote `\r\n` for every `\n`. Notes are now read and written byte for byte, and a note with Windows line endings keeps them on both.
- On Windows, Scaletta would have hung at start on a computer without Omarchy's settings folder: looking for the nearest folder that exists never stopped at the top of a drive.

## 2026-12-07

### Added

- Renaming a note: `F2`, or a click on a piece's title, puts its name in the line at the bottom. `Enter` renames the file and gives every `[[link]]` to it in the notes folder the new name, keeping `#Heading` and `|other words`, and leaving links in code and links to another note of the same name alone. Unsaved words go with the note. A link written with a folder keeps its folder; when another note already has the new name, the links say the folder.
- Messages that need reading stay: a rename, a file that could not be saved or opened, and a change the project could not make are shown brighter at the bottom for ten seconds, through the saves in between, and go when clicked.
- The strip shows the other kinds' pieces too. On a quest's strip, a beat that holds notes is drawn in grey, and pointing at it names them after the quests, under the kind's name; a click opens one on its own tab. The strip's colour, moving a piece and stepping between pieces still count only the kind of the tab.
- Typing `[[` lists the project's notes under the caret, narrowed as the name is typed, as `Ctrl+O` finds them. `↑` and `↓` choose, `Enter` or `Tab` writes the name and closes the link, `Escape` puts the list away. In a link already closed, the name is replaced.
- A map on the dashboard, beside the numbers: press `map`. One piece sits in the centre, chosen from the part's beats on the left, and around it every piece it links to or that links to it, each with the beat it is on. Clicking one around it puts it in the centre; clicking the centre opens it. The dashboard remembers which of the two it showed last.
- Links between notes: `[[Note name]]`, or `[[Note name|other words]]`, as Obsidian writes them. They show like a link with their brackets out of sight, pointing at one names the note, and `Ctrl`+click or `Ctrl+Enter` with the caret on it opens the note. A name is found among the notes `Ctrl+O` lists, then beside the note the link is in; a link to a note that is not there says so.

### Changed

- `Ctrl+1` … `Ctrl+9` go to the words across the top (Write, each kind of piece, Dashboard, Settings), as a browser goes to its tabs, and follow the kinds the project has. The open notes' tabs moved to `Alt+1` … `Alt+9`.

- What belongs on a beat shows without a press: point at a beat and the first line of its note is under the strip. Pressing the beat's name shows the whole note, up to six lines, over the top of the text.
- The six notes of *Narrative Legos* are written again from Ken Levine's talk, each saying what the talk means by that brick. The brick names are unchanged, so placements stay where they are.

### Fixed

- Pointing at a `[[link]]` whose note cannot be found, such as one outside the project's folder, no longer offers to open it.
- The caret no longer disappears after a font is chosen from the font list. Qt hid it when the text moved while the list had the keyboard, and did not show it again.
- The small mark that shows a save climbs in four equal steps, as the logo does. At its small size, and on a screen with a fractional scale, one step rose more than the next.
- The line under the strip that says what belongs on a beat opens and folds the whole note when clicked, as the beat's name does.
- A quoted line (`>`) can be read on every theme. It wore a fixed grey that all but vanished on a mid-toned page; it is now the text's own colour stepped back from the page, in italics as before.
- The marks of the syntax (`#`, `>`, a list's dash or number, a rule, a code fence) follow the theme in the same way: they still recede, and can be made out on any page.
- The search match the caret is on is written in dark ink on its bright highlight.

## 2026-12-06

The work of a review of three things: that nothing you wrote can be lost or altered, that the app stays quick in a large project, and that every page can be used without surprises. With it come keys for working on a piece without the pointer.

### Your files are handled with more care

- `Scaletta.md` keeps every line that is not one of its three lists (parts, pieces, checklists). Notes, headings and comments you add to it are no longer dropped when a setting changes.
- Nothing is rewritten when a file could not be read or written. A rename across many pieces is planned first and only started if it can reach every piece; the status line names a file that could not be updated.
- A piece keeps its byte-order mark and its Windows line endings when it is saved.
- Frontmatter in a form that cannot be changed safely (a list that holds another list or a comment, for example) is left exactly as it is, and the status line says so, instead of being rewritten.
- Renaming a beat in a structure note is followed in the pieces only when it is unmistakably one rename. A beat rename interrupted by a crash or a power cut is finished at the next start.
- A rename made in Settings no longer collides with unsaved words in the piece you have open.
- A kind's folder cannot point outside the project. Pipes, devices and files over 16 MiB in a kind's folder are skipped.
- A new piece cannot take a name that differs from an existing one only in capitals, and a piece name is one line.

### Changed

- `Ctrl+O` lists the notes of the story: the pieces of each kind, the structures, and the notes directly in the project folder. In a folder with no kinds it lists every note, as before.
- The row under the strip gives the room to the pieces of the beat. `+` now sits right after the beat's name, long names are cut with an ellipsis, `‹` and `›` page through a beat with many pieces, and in a narrow window the part's and the structure's names step aside.
- With many kinds of piece, or long names, the tabs scroll and Dashboard and Settings stay in view. With more than nine views, `Alt+8` and `Alt+9` go to Dashboard and Settings.
- A new structure is given to the part at once when the part has nothing placed. A structure cannot take the name of one that already exists, built-in ones included: press `edit` beside it instead.
- Changes made outside the app show when the window gets the focus again, not only when a page is opened.
- Respelling one item of a checklist takes its ticks along in every piece.
- The built-in structures say what each beat is for in Italian as well. Their names and beat names stay the same in every language, because placements are stored by name.
- New parts, kinds, checklists and structures get their first name in the app's language.

### Added

- Keys for working on a piece without the pointer, on a kind's tab: `Alt+←` and `Alt+→` move it one beat back or forward along the strip (past the last beat it is off the structure), `Alt+↑` and `Alt+↓` go to the previous or next piece, `Alt+N` starts a new piece on the same beat, `Alt+C` goes to the checklists (arrows walk them, `Space` ticks, `Escape` returns to the text), `Alt+S` opens the list of structures and `Alt+F` shows or hides the fields.
- A *Shortcuts* section in Settings where each of those keys is changed by pressing the new one, removed with `Backspace`, or put back with `reset`. A key you write with, a key that belongs to the text, a key the app already uses or one another action has is refused, and the reason shows in red under that action. A key a desktop tends to keep for itself, such as anything with Super, is accepted with a note that it may never reach the app.
- `F1` lists these keys as they are set.
- The words on the settings, guide and dashboard pages can be reached with `Tab` and pressed with `Enter` or `Space`.
- In the list of structures, the name field has the keyboard as soon as the list opens, `↓` and `↑` walk the structures and `Enter` chooses.
- A page taller than the window says `↓ more below`, and pressing it pages down.
- The dashboard says why when a structure has no beats to place pieces on.

### Fixed

- Keys typed on the dashboard, the settings, the guide or an empty kind tab no longer reach a document that is not on screen.
- Settings fields: `Escape` undoes what was typed, `Tab` moves on, clicking the next field keeps the keyboard, text typed in one field survives `+` and `×`, and a refused name springs back with the reason in the status line.
- Strip: `Escape` and a refused name give the keyboard back to the text. A new piece goes on the beat whose `+` was pressed, also with `fields` on.
- `edit` in the list of structures only opens the note; it no longer also chooses the structure.
- A note whose folder becomes a kind is shown as a piece without reopening it. Opening a note from another page shows it.
- Removing a kind no longer leaves a tab on nothing. Removing a part above the one shown keeps you on the part you were looking at.
- Two kinds set to one folder by hand in `Scaletta.md` no longer count the pieces twice. Settings refuse a folder another kind already reads.
- The guide on a story that is already set up: unticking and ticking a folder keeps the tab's own name, the structure answer sets the part you were on, the starter checklists are recognised in any language, and a double press counts once.
- The status line no longer runs under the word count.
- Italian: three file-chooser texts and the guide's starter kinds were missing.

### Faster

- A hidden page no longer recomputes on every save. In a project of 3,000 pieces a save went from about 78 ms to 26 ms of project work.
- Pieces are read again only when their size or time changed, and their words are counted only when the dashboard asks.
- The pieces of a large folder are read in the background at start, so the window is there first.
- A rename that touches many pieces writes them as one job with one wait for the disk. Renaming a part across 1,000 pieces went from 2 to 5 seconds to about 0.2 seconds on the test machine.
- The note list for `Ctrl+O` is built when it is first asked for, not at start.

### Tests

- Two new suites, `project_safety_tests` and `piece_safety_tests`, hold the review's cases. `./bin/test` now runs five suites.
- The tests never reach the desktop's file chooser: CMake points them at no session bus.
- A test holds the window's own shortcuts against the list of keys that cannot be given to an action, so a shortcut added to `Main.qml` and not to that list fails.

## 2026-12-05

First public version: Omawrite with a structure to hang a story on.

- Parts, each with a structure, shown as a strip above the text.
- Kinds of piece, each with its own tab and folder.
- Checklists under a piece's title.
- A dashboard of pieces per beat, ticks per checklist item and words per piece.
- Six built-in structures: Hero's Journey, Story Circle, Save the Cat, Kishōtenketsu, Three acts, Narrative Legos.
- A first-run guide that sets up a story in three answers.
- English and Italian.
